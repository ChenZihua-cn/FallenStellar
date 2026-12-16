package ui {
    import flash.display.Bitmap;
    import flash.display.BitmapData;
    import flash.display.GradientType;
    import flash.display.Sprite;
    import flash.filters.BlurFilter;
    import flash.geom.Matrix;
    import flash.geom.Point;
    import flash.geom.Rectangle;
    import flash.utils.ByteArray;

    /** Cell shading for a 216 x 136 terminal. Sources carry only light, hue and edge votes. */
    public final class GlyphScreen extends Sprite {
        [Embed(source="../../assets/ascii/campus.bin", mimeType="application/octet-stream")]
        private static const Campus:Class;
        [Embed(source="../../assets/ascii/library.bin", mimeType="application/octet-stream")]
        private static const Library:Class;
        [Embed(source="../../assets/ascii/classroom.bin", mimeType="application/octet-stream")]
        private static const Classroom:Class;
        [Embed(source="../../assets/ascii/studio.bin", mimeType="application/octet-stream")]
        private static const Studio:Class;
        [Embed(source="../../assets/ascii/emilia.bin", mimeType="application/octet-stream")]
        private static const Emilia:Class;
        [Embed(source="../../assets/ascii/lin.bin", mimeType="application/octet-stream")]
        private static const Lin:Class;

        public static var mode:int = 0;
        public static const MODES:Array = ["彩色", "琥珀", "描边"];
        private static const SOURCES:Object = {campus:Campus, library:Library, classroom:Classroom,
            studio:Studio, emilia:Emilia, lin:Lin};
        private static const COLORS:Array = [0x789fff,0x58bef1,0x58d5b7,0xc3c4e0,0xff92a0,0xff6a42,0xff984d,0xffcf80];
        private static const MASKS:Array = [
            "0000000000000000", "0000000000181800", "0000181800181800", "0008103e10080000",
            "000018187e181800", "0024140814240000", "0038424242423c00", "0042241824424200",
            "00185a3c7e3c5a00", "00247e24247e2400", "0042665a5a424200", "003c42765e403c00",
            "003c7e66667e3c00", "007c667c7c667c00", "007e7e667e7e7e00", "007effffff7e7e00",
            "000000ffff000000", "80c06030180c0603", "1818181818181818", "0103060c183060c0"
        ];
        private static var sheets:Object = {};
        private static var cache:Object = {};
        private static var recent:Array = [];
        private var surface:Bitmap;
        private var halo:Bitmap;
        private var asset:String;
        private var particles:Array = [];
        private var time:int;
        private var shader:int = -1;
        private var haze:Sprite;
        private var evening:Boolean;

        public function GlyphScreen(id:String, shade:String, late:Boolean = false) {
            asset = id;
            evening = late;
            mouseEnabled = mouseChildren = false;
            surface = new Bitmap();
            halo = new Bitmap();
            addChild(surface);
            addChild(halo);
            redraw();
            if (late) {
                var veil:Sprite = new Sprite();
                veil.graphics.beginFill(0x240e20, .14);
                veil.graphics.drawRect(0,0,1080,680);
                veil.graphics.endFill();
                addChild(veil);
            }
            for (var i:int = 0; i < 35; ++i) {
                var dot:Bitmap = new Bitmap();
                // Use only a glyph from the atlas for airborne dust.
                var tile:BitmapData = new BitmapData(8, 8, false, 0);
                tile.copyPixels(sheet(0), new Rectangle((i % 8 == 0 ? 4 : 1) * 8, 250 * 8, 8, 8), new Point());
                dot.bitmapData = tile;
                dot.blendMode = "add";
                dot.x = (i * 293 + 43) % 1080;
                dot.y = (i * 71 + 21) % 680;
                particles.push(dot);
                addChild(dot);
            }
            haze = new Sprite();
            addChild(haze);
            if (shade == "left") curtain(0, [.99,.95,.04,0], [0,98,160,255]);
            if (shade == "map") {
                curtain(0, [.99,.96,.04,0], [0,103,154,255]);
                curtain(Math.PI/2, [0,0,.79,.93], [0,171,199,255]);
            }
            if (shade == "right") curtain(0, [0,.04,.94,.99], [0,95,146,255]);
            if (shade == "flat") curtain(0, [.98,.90,.79,.88], [0,92,197,255]);
            if (shade == "bottom") curtain(Math.PI/2, [.18,.04,.68,.99], [0,104,151,238]);
            curtain(Math.PI/2, [.08,0,.15,.97], [0,90,172,246]);
        }

        private function curtain(angle:Number, alpha:Array, stops:Array):void {
            var matrix:Matrix = new Matrix();
            matrix.createGradientBox(1080, 680, angle);
            haze.graphics.beginGradientFill(GradientType.LINEAR, [0x050910,0x050910,0x050910,0x050910], alpha, stops, matrix);
            haze.graphics.drawRect(0,0,1080,680);
            haze.graphics.endFill();
        }

        private static function pigment(index:int, style:int):uint {
            var tint:uint = style == 1 ? 0xffac5f : (style == 2 ? 0x83e6f8 : COLORS[index >> 5]);
            var v:Number = (index & 31) / 31;
            var a:Number = Math.min(1, .17 + Math.pow(v, .70) * 1.11);
            var white:Number = Math.pow(v, 2.9) * .90;
            var r:int = a * ((tint >> 16) * (1-white) + 255 * white);
            var g:int = a * ((tint >> 8 & 255) * (1-white) + 255 * white);
            var b:int = a * ((tint & 255) * (1-white) + 255 * white);
            return r << 16 | g << 8 | b;
        }

        private static function sheet(style:int):BitmapData {
            if (sheets[style]) return sheets[style];
            var pixels:Vector.<uint> = new Vector.<uint>();
            var patterns:Array = [];
            for each (var mask:String in MASKS) {
                var bytes:Array = [];
                for (var j:int = 0; j < 16; j += 2) bytes.push(parseInt(mask.substr(j,2),16));
                patterns.push(bytes);
            }
            for (var row:int = 0; row < 256; row++) {
                var fg:uint = pigment(row, style);
                var bg:uint = 0x050910;
                for (var y:int = 0; y < 8; ++y) {
                    for (var k:int = 0; k < MASKS.length; ++k) {
                        var bits:int = patterns[k][y];
                        for (var x:int = 128; x; x >>= 1) pixels.push(bits & x ? fg : bg);
                    }
                }
            }
            var atlas:BitmapData = new BitmapData(8 * MASKS.length, 2048, false, 0);
            atlas.setVector(atlas.rect, pixels);
            sheets[style] = atlas;
            return atlas;
        }

        private static function paint(name:String, style:int):Object {
            var key:String = name + style;
            if (cache[key]) return cache[key];
            var type:Class = SOURCES[name];
            var cells:ByteArray = new type();
            cells.uncompress();
            var atlas:BitmapData = sheet(style);
            var portrait:Boolean = name == "lin" || name == "emilia";
            var buffer:BitmapData = new BitmapData(1728,1088,false,0x050910);
            var from:Rectangle = new Rectangle(0,0,8,8);
            var dest:Point = new Point();
            buffer.lock();
            for (var i:int = 0; i < 216*136; ++i) {
                var color:int = cells.readUnsignedByte();
                var edge:int = cells.readUnsignedByte();
                var light:int = color & 31;
                var slope:int = edge >> 2;
                // Faces need dark lashes and bright irises. Preserve luminance across
                // strong transitions instead of outlining every strand in white.
                var glyph:int = Math.min(15, int(light * (portrait ? .58 : .52) + .72));
                if (style == 2) {
                    if (slope < 7) continue;
                    light = Math.min(31, 8 + slope);
                    glyph = 16 + (edge & 3);
                } else if (portrait && slope > 19 && light < 15) {
                    glyph = 16 + (edge & 3);
                    light = Math.min(21, 1 + light * .94 + slope * .066);
                } else if (!portrait && slope > 13 && light < 21) {
                    glyph = 16 + (edge & 3);
                    light = Math.min(30, 5 + light * .73 + slope * .19);
                }
                if (!glyph) continue;
                from.x = glyph * 8;
                from.y = ((color & 224) + light) * 8;
                dest.x = i % 216 * 8;
                dest.y = int(i / 216) * 8;
                buffer.copyPixels(atlas, from, dest);
            }
            buffer.unlock();
            var glow:BitmapData = new BitmapData(432,272,false,0);
            glow.draw(buffer, new Matrix(.25,0,0,.25), null, null, null, true);
            glow.applyFilter(glow, glow.rect, new Point(), new BlurFilter(5,5,2));
            cache[key] = {ink:buffer, bloom:glow};
            recent.push(key);
            if (recent.length > 6) delete cache[recent.shift()];
            return cache[key];
        }

        public function set clean(value:Boolean):void { haze.visible = !value; }

        public function redraw():void {
            shader = mode;
            var layer:Object = paint(asset, mode);
            surface.bitmapData = layer.ink;
            halo.bitmapData = layer.bloom;
            surface.smoothing = halo.smoothing = true;
            surface.width = halo.width = 1080;
            surface.height = halo.height = 680;
            halo.blendMode = "add";
            halo.alpha = .54;
        }

        public function tick():void {
            if (shader != mode) redraw();
            ++time;
            halo.alpha = (evening ? .53 : .67) + .048 * Math.sin(time * .045);
            for (var i:int = 0; i < particles.length; i++) {
                var dot:Bitmap = particles[i];
                dot.x = (dot.x + .24 + .16 * Math.sin(i + time * .046)) % 1080;
                dot.y = (dot.y + 680 - .08 - i % 5 * .08) % 680;
                dot.alpha = .26 + .25 * Math.sin(i * 9 + .08 * time);
            }
        }
    }
}
