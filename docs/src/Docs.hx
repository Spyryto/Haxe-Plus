import haxe.Json;
import sys.FileSystem;
import sys.io.File;
using StringTools;

typedef Page = {
    var url:String;
    var title:String;
    var text:String;
    var html:String;
}

class Docs {
    static inline var source = "docs/pages";
    static inline var output = "build/docs";

    public static function readPage(name:String, html:String):Page {
        if (!~/^[a-z0-9]+(-[a-z0-9]+)*\.html$/.match(name))
            throw "Invalid page filename: " + name;
        final roots = [for (root in Xml.parse(html).elements()) root];
        if (roots.length != 1 || roots[0].nodeName != "article")
            throw name + ": expected one article";
        final headings = [for (heading in roots[0].elementsNamed("h1")) heading];
        if (headings.length != 1 || plainText(headings[0]) == "")
            throw name + ": expected one nonempty h1";
        return {url: name, title: plainText(headings[0]), text: plainText(roots[0]), html: html};
    }

    static function plainText(node:Xml):String {
        function collect(n:Xml):String {
            return switch n.nodeType {
                case PCData | CData: n.nodeValue;
                case Element | Document: [for (child in n) collect(child)].join(" ");
                default: "";
            };
        }
        return ~/\s+/g.replace(collect(node), " ").trim();
    }

    static function esc(value:String):String return value.htmlEscape(true);

    public static function indexJson(pages:Array<Page>):String {
        return Json.stringify([for (p in pages) {url: p.url, title: p.title, text: p.text}], null, "  ");
    }

    public static function render(page:Page, pages:Array<Page>):String {
        final links = [for (p in pages)
            '<li data-search="${esc(p.text)}"><a href="${esc(p.url)}"'
            + (p.url == page.url ? ' aria-current="page"' : '')
            + '>${esc(p.title)}</a></li>'].join("\n");
        return '<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>${esc(page.title)} | Haxe Docs</title>
<link rel="stylesheet" href="style.css">
<script defer="defer" src="search.js"></script>
</head>
<body>
<header><a class="brand" href="index.html">Haxe<span> Docs</span></a>
<a href="https://github.com/Spyryto/Haxe-Plus">GitHub</a></header>
<div class="layout">
<aside>
<div id="search-ui" hidden>
<label for="search">Search documentation</label>
<input id="search" type="search" placeholder="Search pages…" autocomplete="off">
<p id="search-status" role="status"></p>
</div>
<nav aria-label="Documentation"><ul id="pages">${links}</ul></nav>
</aside>
<main id="content">${page.html}</main>
</div>
<footer>Haxe Plus · <a href="index.json">JSON index</a> · <a href="repo.json">Repository JSON</a></footer>
</body>
</html>';
    }

    static function main():Void {
        final names = [for (name in FileSystem.readDirectory(source)) if (name.endsWith(".html")) name];
        names.sort(Reflect.compare);
        if (!names.remove("index.html")) throw "Missing docs/pages/index.html";
        for (preferred in ["cli.html", "getting-started.html"])
            if (names.remove(preferred)) names.unshift(preferred);
        names.unshift("index.html");
        final pages = [for (name in names) readPage(name, File.getContent(source + "/" + name))];
        final repo = RepoTool.repositoryIndex();
        pages.push(readPage("repository.html", RepoTool.repositoryArticle(repo)));
        names.push("repository.html");
        FileSystem.createDirectory(output);
        // Remove stale generated HTML pages; never touch source files.
        for (name in FileSystem.readDirectory(output))
            if (name.endsWith(".html") && !names.contains(name) && !FileSystem.isDirectory(output + "/" + name))
                FileSystem.deleteFile(output + "/" + name);
        for (page in pages) File.saveContent(output + "/" + page.url, render(page, pages));
        File.saveContent(output + "/index.json", indexJson(pages));
        File.saveContent(output + "/repo.json", Json.stringify(repo, null, "  "));
        File.copy("docs/style.css", output + "/style.css");
        Sys.println('Generated ${pages.length} documentation pages in ${output}');
    }
}
