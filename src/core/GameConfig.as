package core {
    import flash.text.Font;

    public final class GameConfig {
        public static const SCREEN_WIDTH:int = 1080;
        public static const SCREEN_HEIGHT:int = 680;
        public static const FPS:int = 30;
        public static const FONT_SIZE:int = 18;
        public static const DEFAULT_FONT:String = pick(["Microsoft YaHei", "PingFang SC", "Noto Sans CJK SC", "SimHei"], "Microsoft YaHei");
        public static const SERIF:String = pick(["SimSun", "Songti SC", "Noto Serif CJK SC"], "SimSun");
        public static const MONO:String = pick(["Consolas", "Menlo", "DejaVu Sans Mono"], "Consolas");
        public static const COLOR_BACKGROUND:uint = 0x101529;
        public static const COLOR_TEXT:uint = 0xF6F1DB;
        public static const COLOR_HIGHLIGHT:uint = 0xFFCE88;
        public static const MINT:uint = 0x8BDFD5;
        public static const PINK:uint = 0xFFABAC;
        public static const MUTED:uint = 0xA2ADD0;
        public static const RULE:uint = 0x455574;

        private static function pick(names:Array, fallback:String):String {
            var installed:Object = {};
            for each (var f:Font in Font.enumerateFonts(true)) installed[f.fontName] = true;
            for each (var name:String in names) if (installed[name]) return name;
            return fallback;
        }
    }
}
