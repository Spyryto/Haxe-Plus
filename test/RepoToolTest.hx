class RepoToolTest {
    static function require(condition:Bool, message:String):Void {
        if (!condition) throw message;
    }

    static function main():Void {
        final paths = ["tools/RepoTool.hx", "test/RepoToolTest.hx"];
        final files = RepoTool.index(paths);
        require(files[0].kind == "haxe" && files[1].kind == "test", "Classification");
        final hits = RepoTool.find(paths, "class RepoTool", 1);
        require(hits.length == 1 && hits[0].path == paths[0] && hits[0].line > 0, "Text query with source location");
        final xml = '<haxe><class path="RepoTool" file="tools/RepoTool.hx"><foo public="1"><c path="Int"/></foo></class><class path="String" file="/std/String.hx"/></haxe>';
        final api = RepoTool.symbols(xml, paths, "foo");
        require(api.length == 1 && api[0].path == "RepoTool" && api[0].file == paths[0], "Typed XML and project source filtering");
        require(RepoTool.symbols(xml, paths, "missing").length == 0, "Symbol query");
        Sys.println("RepoTool tests passed");
    }
}
