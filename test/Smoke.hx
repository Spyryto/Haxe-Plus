class Smoke {
    static function main():Void {
        final answer:Int = SmokeMacro.answer();
        if (answer != 42) throw "Macro smoke test failed";
        Sys.println("Haxe Plus smoke test passed");
    }
}
