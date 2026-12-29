import haxe.Json;
using StringTools;

class DocsTest {
    static function require(condition:Bool, message:String):Void {
        if (!condition) throw message;
    }

    static function main():Void {
        final home = Docs.readPage("index.html", '<article><h1>Haxe &amp; Docs</h1><p>Typed <code>macros</code></p></article>');
        final other = Docs.readPage("other.html", '<article><h1>Other</h1><p>Second page</p></article>');
        final pages = [home, other];
        require(home.title == "Haxe & Docs", "Title extraction");
        require(home.text.indexOf("Typed macros") >= 0, "Nested text extraction");
        final html = Docs.render(home, pages);
        require(html.contains("Haxe &amp; Docs"), "Escaped title");
        require(html.contains('href="other.html"'), "Navigation");
        require(html.contains('href="index.html" aria-current="page"'), "Current page");
        require(html.contains("data-search="), "Offline search data");
        final index:Array<{url:String, title:String, text:String}> = Json.parse(Docs.indexJson(pages));
        require(index.length == 2 && index[0].title == home.title && index[0].url == home.url, "JSON index");
        var rejected = false;
        try {
            Docs.readPage("invalid.html", "<article><p>No heading</p></article>");
        } catch (_:Dynamic) {
            rejected = true;
        }
        require(rejected, "Missing title must fail");
        Sys.println("Haxe Docs tests passed");
    }
}
