package ui {
    import flash.display.Bitmap;
    import flash.display.BitmapData;

    /** Hand-lettered sprites. A character is one pixel on the small type grid. */
    public final class PixelType {
        private static const INKS:Object = {
            k:0x0b0b19, d:0x26213e, b:0x49406a, m:0x80709a, l:0xb5b2cd,
            w:0xfff5dc, y:0xffc152, o:0xe87648, r:0xb24654, p:0xf6969a,
            u:0x476c9b, s:0x87cdf2, t:0x297578, g:0x72e0ba, f:0xf9bd92
        };
        private static const TYPE:Object = {
            bell:[
                "...........wwww...wwww...........",
                "..........w.a..w.w..a.w..........",
                "..........w..a.w.w.a..w..........",
                "...........wwwwaaawwww...........",
                "............aawwwwwaa............",
                "..........wwwkkkkkkkwww..........",
                ".........wwkaaaaaaaaakww.........",
                "........wwkawwwwwaaaaakww........",
                ".......wwkawwwaaaaaaaaakww.......",
                ".......wkaawaaaaaaaaaaaakw.......",
                ".......wkawaaaaaaaaaaaaakw.......",
                "...ww..wkaakkkaaaaakkkaakw..ww...",
                "..waw..wkaakwkaaaaakwkaakw..waw..",
                ".waaww.wkaakkkaaaaakkkaakw.wwaaw.",
                "wawwwwwwkaaaaaaakaaaaaaakwwwwwwaw",
                ".wwaawwkaaaaakkakakkaaaaakwwaaww.",
                "...wwwwkaaaaaaaaaaaaaaaaakwwww...",
                ".....wwkkkkkkkkkkkkkkkkkkkww.....",
                "....wwaaaaaaaaaaaaaaaaaaaaaww....",
                "...wwaawwwwwwwwwwwwwwwwwwwaaww...",
                "...wkkkkkkkkkkkkkkkkkkkkkkkkkw...",
                "....wwwwwwwwwwwwwwwwwwwwwwwww....",
                ".............wkaaakw.............",
                "..............wwwww.............."
            ],
            cat:[
                "........w.............w..........",
                ".......waw...........waw.........",
                ".......waaw.........waaw.........",
                "......wwaaawwwwwwwwwaaaww........",
                "......wkaawwwwwwwwwwwaakw........",
                "......wkawwwkkwwwkkwwwakw........",
                ".....wkkwwwkkwwwwwkkwwwkkw.......",
                ".....wkwkkwwwwwwwwwwwkkwkw.......",
                ".....wkwkawwwwwwwwwwwakwkw.......",
                "..wwwwkwkkwwwwkkkwwwwkkwkwwww....",
                "....wwkwaawwwwkwkwwwwaawkw.......",
                "...w..wkwwwkkkwwwkkkwwwkw.w...ww.",
                ".......wkkwwwwwwwwwwwkkw.....waw.",
                "........wwkkkaaaaakkkww....wwaaw.",
                ".wwwwwwwwkwaakwawkaawkw.wwwaaaw..",
                ".wkkkkkkkwwwakkakkawwwkkkaaaww...",
                ".wkwwwwwwwwkkwwwwwkkwwwwwwkw....",
                "..wkwwaaaawwwkkwkkwwwaaawwkw....",
                "..wkwwwwwwwwwwwkwwwwwwwwwwkw....",
                "..wkwwaaaawwwwwkwwwwwaaawwkw....",
                "..wkwwwwwwwwwwwkwwwwwwwwwwkw....",
                "..wwkkkkkkwwwwwkwwwwwkkkkkww....",
                "....wwwwwwkkkkkkkwwwwwwww.......",
                "...........wwwwwww..............."
            ],
            ray:[
                ".........................wwww....",
                ".......................wwaaaaww..",
                "......................wakwwwwaw..",
                ".....................wak....waw..",
                "....................wak....waw...",
                "...................wak......w....",
                "............wwwwwwwwkw...........",
                "..........wwaaaaaaaakww..........",
                "wwwww....waawwwwaaaaaaaw....wwwww",
                "waaaawwwwaawwaaaaaaaaaaawwwwaaaaw",
                ".wwaaaaawwwwwwwwwwwwwwwwwaaaaaww.",
                "..wwaawwwkkkkkwkwwwkkkkkwwwaaww..",
                "...wwawwkwwwwwkkwkkwwwwwkwwaww...",
                "....wwwwkwkkkwkwwwkwkkkwkwwww....",
                ".....wawkwkawwkwwwkwwakkkwaw.....",
                ".....wawkwkkkwkwwwkwkkkwkwaw.....",
                ".....wawkwwwwwkwwwkwwwwwkwaw.....",
                "....wwawkkkkkkwwwwwkkkkkkwaww....",
                "...wawwaawwwwkkwwwkkwwwwaawwaw...",
                "..wwww.awwwwwwwkkkwwwwwwwa.wwww..",
                ".......wwwwwwwwwwwwwwwwwww.......",
                "........wwaaaawwwwwaaaaww........",
                "..........wwwaaaaaaawww..........",
                ".............wwwwwww............."
            ],
            star:["....a....","....a....","...awa...","..awwwa..","aawwwwwaa","..awwwa..","...awa...","....a....","....a...."],
            drop:["..w..",".waw.",".waw.","waaaw","wwwww","..a.."],
            page:["wwwww","waaww","wwwww","waaww","wwww."],
            note:["..aaa","..a.a","..a..","aaa..","awa..","aa..."],
            pilot:[
                ".....kkk.......",
                "...kkgggkkk....",
                "..kgttttgggk...",
                ".kgtkkddkktgk..",
                ".ktkbbdddbktk..",
                "kktkdkddkdkttk.",
                "kykkfffkfffkyk.",
                "kokfkffwfkfkok.",
                "kokfkffffkfkok.",
                ".kkkffrrffkkk..",
                "...kyyyyyyok...",
                "..kgtoooottkk..",
                "..ktgttgtgtkyo.",
                "..ktttdwdttk.o.",
                "..kfggdbdggk...",
                "...kddddddk....",
                "...kuuukuuuk...",
                "...kddkkddk....",
                "...kkkkkkkk...."
            ],
            back:[
                ".....kkk.......",
                "...kkgggkkk....",
                "..kgttttgggk...",
                ".kgtkkggkktgk..",
                ".ktkddttddktk..",
                "kktkttttttkttk.",
                "kykttttttttkyk.",
                "kokttttttttkok.",
                "kokddddddddkok.",
                ".kkkddddddkkk..",
                "...kyyyyyyok...",
                "..kgtoyootgkk..",
                "..kttkoowktkyo.",
                "..kttkooyktk.o.",
                "..kfggdddggk...",
                "...kddddddk....",
                "...kuuukuuuk...",
                "...kddkkddk....",
                "...kkkkkkkk...."
            ],
            emilia:[
                ".....kkkkkk....",
                "...kkwwfwfwk...",
                "..kwwwwfffywk..",
                "..kwffyyffffk..",
                ".kwwwyffyfffwk.",
                ".kwfyfffwyffyk.",
                ".kwyfkfffkfyyk.",
                ".kwyfkfffkffyk.",
                ".kffwpfffpwffk.",
                ".kfywfffffwyfk.",
                ".kffkgwwwgkffk.",
                ".kwkwwgtgwwkwk.",
                ".kfkfddbgdfkfk.",
                "..ykfwwdwffky..",
                "...kttwwtttk...",
                "...kgggtgggk...",
                "....kwwkwwk....",
                "....kddkddk....",
                "....kkkkkkk...."
            ],
            lin:[
                ".....kkkkkk....",
                "...kkbbbbbkk...",
                "..kbmmmmbbbbk..",
                "..kmbbdddmbkk..",
                ".kbbbdkdddbopk.",
                ".kbdbffkddbbdk.",
                ".kddfkffdkfdok.",
                ".kddfkfffkfdrk.",
                ".kdbfpfffpbdkk.",
                "..kdbfffffbdk..",
                "...kwwrrrwwk...",
                "...kuuwywuuuk..",
                "..kuusbwbsuuk..",
                "..kuukkykkuuk..",
                "..kfdkdddodfk..",
                "...kbbbbbbbk...",
                "....kddkddk....",
                "....kookook....",
                "....kkkkkkk...."
            ],
            board:[
                "...kkkkkkkkkkk..",
                "..koyyyyyyyyook.",
                ".koywwwwwwwwwok.",
                ".koywuuwwuuwwok.",
                ".koywwwwwwwwwok.",
                ".koywuuuuuwwwok.",
                ".koywwwwwwwwwok.",
                "..kkkkkkkkkkkk..",
                "......kook......",
                "......krrk......",
                ".....kddddk....."
            ],
            desk:[
                "...........kkk..",
                "..........kyyok.",
                ".....kk.kk.kk...",
                "...kkwwkwwkk....",
                "..kouuwkwuuok...",
                ".koywwwwwwwyok..",
                "koyyyyyyyyyyyok.",
                "krrrrrrrrrrrrrk.",
                "kbbbbbbbbbbbbbk.",
                ".kddk.....kddk..",
                ".kkkk.....kkkk.."
            ],
            mixer:[
                "..kkkkkkkkkkk...",
                ".kdddddddddddk..",
                ".kdgsgsddorrdk..",
                ".kdddddddddddk..",
                "kbbbbbbbbbbbbbk.",
                "kdwdbgwbdwdboak.",
                "kbbwbdbbdbwbdak.",
                "kdbdbdwbdwbdgak.",
                "klllllllllllllk.",
                ".kddk.....kddk..",
                ".kkkk.....kkkk.."
            ],
            door:[
                "..kkkkkkkkkkk..",
                ".kaaaaaaaaaaak.",
                ".kwkkwwwwwkkak.",
                ".kwkssssssskak.",
                ".kwksuuuuuskak.",
                ".kwksuuuuuskak.",
                ".kwkssssssskak.",
                ".kwkkkkkkkkkak.",
                ".kwkdddddddkak.",
                ".kwkdddddwwkak.",
                ".kwkdddddyokak.",
                ".kwkdddddddkak.",
                ".kwkdddddddkak.",
                ".kwkdddddddkak.",
                ".kwkdddddddkak.",
                "kaawwwwwwwwwaak"
            ]
        };
        private static var cache:Object = {};

        public static function echo(room:String):String {
            return room == "campus" ? "bell" : room == "library" ? "cat" : "ray";
        }

        public static function glyph(id:String, size:Number = 1, accent:uint = 0xffbc61, step:int = 0):Bitmap {
            var key:String = id + ":" + accent + "/" + step;
            if (!cache[key]) {
                var rows:Array = TYPE[id];
                var w:int = 0;
                for each (var row:String in rows) w = Math.max(w, row.length);
                var data:BitmapData = new BitmapData(w, rows.length, true, 0);
                for (var y:int = 0; y < rows.length; ++y) {
                    row = rows[y];
                    for (var x:int = 0; x < row.length; ++x) {
                        var ch:String = row.charAt(x);
                        if (ch == ".") continue;
                        var ink:uint = ch == "a" ? accent : INKS[ch];
                        var shift:int = 0;
                        if (step && y >= rows.length - 3 && ((x <= 6) == (step == 1))) shift = 2;
                        data.setPixel32(x, y - shift, 0xff000000 | ink);
                    }
                }
                cache[key] = data;
            }
            var b:Bitmap = new Bitmap(cache[key], "always", false);
            b.scaleX = b.scaleY = size;
            return b;
        }
    }
}
