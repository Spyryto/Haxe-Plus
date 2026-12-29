class SmokeMacro {
    public static macro function answer():haxe.macro.Expr.ExprOf<Int> {
        return macro 42;
    }
}
