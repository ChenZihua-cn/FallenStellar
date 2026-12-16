package ui {
    import flash.text.TextField;

    public final class TitlePage extends Page {
        private var meter:TextField;
        private var index:int;

        public function TitlePage(callback:Function, saved:String, music:Boolean, found:int) {
            super(callback);
            backdrop("campus", "left");
            label("●", 57, 50, 14, 0xFC794B, 24);
            label("A K I T S U    /    R A D I O", 84, 50, 15, SUN, 351, MONO);
            label("星落时分", 49, 117, 84, 0xFFF4D9, 498, BOOK, 131);
            label("F A L L E N   S T E L L A R", 63, 244, 21, 0xF9B980, 468, "Georgia");
            label("钟楼敲过六下。最后一声，留给你。", 61, 307, 18, 0xCBC8BD, 463);
            button(saved ? "continue" : "new", (saved ? "继续收听" : "开始故事") + "      [ Z / Enter ]",
                60, 396, 365, SUN, 23, 52);
            if (saved) {
                label(saved, 66, 446, 15, DIM, 283);
                button("new", "＋  新的故事  [ N ]", 61, 491, 290, INK, 18);
            } else {
                label("九月十七日   /   距离停播还有三天", 63, 455, 16, DIM, 406);
            }
            button("help", "操作说明   H", 63, 559, 156, INK, 16);
            button("album", "结局册   " + found + " / 8   R", 221, 559, 192, INK, 16);
            label("FM  97.0", 62, 621, 16, SUN, 113, MONO);
            meter = label("", 153, 620, 16, 0xDA8A59, 249, MONO);
            label("G   切换显像      I   鉴赏", 604, 619, 16, INK, 290, null, 40, "right");
            button("music", "V   音乐 " + (music ? "开" : "关"), 909, 619, 119, INK, 16, 38, "right");
        }

        override public function tick():void {
            super.tick();
            if (++index % 3) return;
            var s:String = "";
            for (var i:int = 0; i < 19; ++i) {
                var a:Number = Math.sin(i * .4 + index * .08) * Math.cos(i * .6 - index * .05);
                s += ".:!|".charAt(int(Math.abs(a) * 3.99));
            }
            meter.text = s;
        }
    }
}
