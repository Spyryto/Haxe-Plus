import haxe.Json;
import sys.FileSystem;
import sys.io.File;
import sys.io.Process;
using StringTools;

typedef RepoFile = { path:String, kind:String, bytes:Int };
typedef Hit = { path:String, line:Int, text:String };
typedef Symbol = { path:String, kind:String, file:String, xml:String };

class RepoTool {
    static function tracked():Array<String> {
        final p = new Process("git", ["ls-files", "-z", "--cached"]);
        final output = p.stdout.readAll().toString();
        final error = p.stderr.readAll().toString();
        final code = p.exitCode();
        p.close();
        if (code != 0) throw error;
        final paths = [for (path in output.split("\x00")) if (path != "" && FileSystem.exists(path) && !FileSystem.isDirectory(path)) path];
        paths.sort(Reflect.compare);
        return paths;
    }

    static function kind(path:String):String {
        if (path.startsWith("test/") || path.startsWith("tests/")) return "test";
        if (path.endsWith(".hx")) return "haxe";
        if (path.endsWith(".md") || path.endsWith(".html")) return "documentation";
        if (path.endsWith(".hxml") || path.endsWith(".yml") || path.endsWith(".json")) return "configuration";
        return "other";
    }

    public static function index(paths:Array<String>):Array<RepoFile> {
        return [for (path in paths) {path: path, kind: kind(path), bytes: FileSystem.stat(path).size}];
    }

    public static function find(paths:Array<String>, query:String, limit:Int = 50):Array<Hit> {
        if (query.trim() == "") throw "Empty query";
        final hits:Array<Hit> = [];
        final needle = query.toLowerCase();
        for (path in paths) {
            if (kind(path) == "other" || FileSystem.stat(path).size > 1024 * 1024) continue;
            final lines = File.getContent(path).split("\n");
            for (i in 0...lines.length) {
                if (lines[i].toLowerCase().indexOf(needle) < 0) continue;
                hits.push({path: path, line: i + 1, text: lines[i].trim()});
                if (hits.length >= limit) return hits;
            }
        }
        return hits;
    }

    // Consume Haxe's typed XML, retaining its exact type and metadata representation.
    public static function symbols(xml:String, paths:Array<String>, query:String = ""):Array<Symbol> {
        final root = Xml.parse(xml).firstElement();
        if (root == null || root.nodeName != "haxe") throw "Expected Haxe compiler XML";
        final result:Array<Symbol> = [];
        for (node in root.elements()) {
            final name = node.get("path");
            final file = node.get("file");
            if (name == null || file == null) continue;
            final normalized = file.replace("\\", "/");
            var source:Null<String> = null;
            for (path in paths) {
                if (path.endsWith(".hx") && (normalized == path || normalized.endsWith("/" + path))) {
                    source = path;
                    break;
                }
            }
            if (source == null) continue;
            final data = node.toString();
            if (query != "" && data.toLowerCase().indexOf(query.toLowerCase()) < 0) continue;
            result.push({path: name, kind: node.nodeName, file: source, xml: data});
        }
        result.sort((a, b) -> Reflect.compare(a.path, b.path));
        return result;
    }

    public static function repositoryIndex():Array<RepoFile> return index(tracked());

    public static function repositoryArticle(files:Array<RepoFile>):String {
        final rows = [for (f in files)
            '<tr><td><code>${f.path.htmlEscape(true)}</code></td><td>${f.kind}</td><td>${f.bytes}</td></tr>'].join("\n");
        return '<article><h1>Repository index</h1><p>Generated from Git-tracked files. <a href="repo.json">Machine-readable JSON</a>.</p><table><thead><tr><th>Path</th><th>Kind</th><th>Bytes</th></tr></thead><tbody>${rows}</tbody></table></article>';
    }

    static function emit(value:Dynamic):Void {
        Sys.println(Json.stringify(value, null, "  "));
    }

    static function main():Void {
        final args = Sys.args();
        if (args.length == 0 || args[0] == "help") {
            Sys.println("hp index | find <literal> | symbols <compiler.xml> [literal]");
            return;
        }
        final paths = tracked();
        switch args[0] {
            case "index" if (args.length == 1): emit(index(paths));
            case "find" if (args.length == 2): emit(find(paths, args[1]));
            case "symbols" if (args.length == 2 || args.length == 3):
                emit(symbols(File.getContent(args[1]), paths, args.length == 3 ? args[2] : ""));
            default:
                Sys.stderr().writeString("Invalid arguments. Run hp help.\n");
                Sys.exit(2);
        }
    }
}
