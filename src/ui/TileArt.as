package ui {
    import core.GridWorld;
    import flash.display.Bitmap;
    import flash.display.BitmapData;
    import flash.geom.Rectangle;

    /** A tile is 18 by 16 type cells. All decoration is deterministic and shares the collision map. */
    public final class TileArt {
        private static var rooms:Object = {};
        private var image:BitmapData;
        private var seed:uint = 29;
        private var outdoor:Boolean;
        private var stacks:Boolean;
        private var inks:Array;

        public static function floor(world:GridWorld, late:Boolean):Bitmap {
            var key:String = world.room + (late ? "pm" : "am");
            if (!rooms[key]) rooms[key] = new TileArt(world, late).image;
            var b:Bitmap = new Bitmap(rooms[key]);
            b.scaleX = b.scaleY = 3;
            return b;
        }

        public function TileArt(w:GridWorld, late:Boolean) {
            image = new BitmapData(w.width * 18, w.height * 16, true, 0);
            outdoor = w.room == "campus";
            stacks = w.room == "library";
            inks = outdoor ? (late ? [0x392d51,0x443054,0x553957,0x281f3e] : [0x423c62,0x4a4167,0x54476c,0x312d52]) :
                stacks ? [0x563541,0x653e47,0x71464b,0x422939] : [0x283850,0x31445b,0x384e62,0x232c41];
            image.lock();
            var x:int, y:int;
            for (y = 1; y < w.height - 1; ++y)
                for (x = 1; x < w.width - 1; ++x)
                    tile(x * 18,y * 16);
            frame(w);
            for (y = 1; y < w.height - 1; ++y) {
                for (x = 1; x < w.width - 1; ++x) {
                    var xx:int = x * 18, yy:int = y * 16;
                    var c:String = w.tile(x,y);
                    if (c == "^") tree(xx,yy);
                    if (c == "~") water(xx,yy,w.tile(x-1,y) != "~",w.tile(x+1,y) != "~",w.tile(x,y-1) != "~",w.tile(x,y+1) != "~");
                    if (c == "=" || c == "#") {
                        if (stacks) shelf(xx,yy);
                        else if (outdoor) bench(xx,yy);
                        else table(xx,yy,w.tile(x-1,y) == "=");
                    }
                }
            }
            light(late);
            image.unlock();
        }

        // Window muntins break each shaft into narrow bands of sunset.
        private function light(late:Boolean):void {
            var pixels:Vector.<uint> = image.getVector(image.rect);
            for (var y:int = 0; y < image.height; ++y) {
                for (var x:int = 0; x < image.width; ++x) {
                    var index:int = y * image.width + x;
                    var color:uint = pixels[index];
                    if (!color) continue;
                    var edge:Number = Math.min(1, (.38 + Math.min(x - 9, 334 - x, y + 9, 153 - y) / 40));
                    var ray:int = (x + int(y * (late ? .74 : .39)) + 35) % 54;
                    var shine:Number = 0;
                    if (outdoor) {
                        shine = Math.max(0, (100 - y - .18 * Math.abs(x - 171)) / 110);
                        if ((x + int(y * .37)) % 118 < 37) shine *= .35;
                    } else if (y > 10 && ray > 14 && ray < 47 && Math.abs(31 - ray) > 1) {
                        shine = Math.max(0,(late ? 165 - y : 111 - y) / 138);
                        if (y % 48 < 3) shine *= .22;
                    }
                    var v:Number = (.70 + .30 * edge) * (late ? .86 : 1);
                    var r:int = Math.min(255, ((color >> 16) & 255) * v + shine * 72);
                    var g:int = Math.min(255, ((color >> 8) & 255) * v + shine * 39);
                    var b:int = Math.min(255, (color & 255) * v + shine * 12 + (late ? 9 : 0));
                    pixels[index] = 0xff000000 | r << 16 | g << 8 | b;
                }
            }
            image.setVector(image.rect,pixels);
        }

        private function roll(n:int):int {
            seed = (seed * 16807) % 2147483647;
            return int(seed % n);
        }

        private function rect(x:int,y:int,w:int,h:int,color:uint):void {
            image.fillRect(new Rectangle(x,y,w,h),0xff000000 | color);
        }

        private function tile(x:int,y:int):void {
            var h:int = outdoor ? 8 : 4;
            for (var i:int = 0; i < 16; i += h) {
                rect(x,y+i,18,h,inks[roll(2)]);
                rect(x,y+i,18,1,inks[3]);
                rect(x + ((i / h) % 2 ? 8 : 0),y+i,1,h,inks[3]);
                for (var q:int = 0; q < 3; ++q)
                    rect(x+2+roll(11),y+i+1+roll(h-1),1+roll(5),1,inks[2]);
            }
            if (outdoor && (x < 90 || x > 233) && roll(3) == 0) {
                for (var j:int = 0; j < 6; ++j) {
                    var u:int = x + roll(16), v:int = y + 1 + roll(14);
                    rect(u,v,2,1,0x975759);
                    rect(u+1,v-1,1,1,0xf99c69);
                }
            }
        }

        private function frame(w:GridWorld):void {
            var rim:uint = stacks ? 0xd69761 : outdoor ? 0xb16c77 : 0x86b9bb;
            var shadow:uint = 0x19182f;
            rect(14,11,314,5,shadow);
            rect(14,11,314,1,rim);
            rect(14,144,314,7,shadow);
            rect(14,144,314,2,rim);
            rect(14,11,4,140,shadow);
            rect(324,11,4,140,shadow);
            rect(17,11,1,135,inks[2]);
            rect(324,11,1,135,inks[2]);
            for (var i:int = 0; i < 18; ++i) {
                var x:int = 16 + i * 18;
                rect(x,144,4,5,inks[1]);
                rect(x,143,4,2,rim);
                if (outdoor) {
                    rect(x,5,3,8,shadow);
                    rect(x-1,4,5,2,0x815371);
                    rect(x,3,3,1,0xffc075);
                    for (var k:int = 0; k < 4; ++k) rect(x+3+k*4,7,1,5,inks[3]);
                    rect(x,6,18,1,0x95627e);
                    if (i % 4 == 0 || i == 17) {
                        rect(x,1,3,4,0xff9336);
                        rect(x+1,1,1,3,0xfff4a0);
                        rect(x-1,0,5,1,shadow);
                    }
                } else if (i < 17) {
                    rect(x+2,0,18,12,shadow);
                    rect(x+3,0,16,10,inks[2]);
                    if (i % 3 != 0) {
                        rect(x+4,0,14,9,0x875a80);
                        rect(x+4,2,14,7,stacks ? 0xffb575 : 0xba94a3);
                        rect(x+4,6,14,3,stacks ? 0xffda8b : 0xffc69b);
                        rect(x+10,0,1,9,shadow);
                        rect(x+4,3,14,1,shadow);
                    }
                }
            }
            for (var y:int = 1; y < 9; ++y) {
                if (outdoor) {
                    // A border of wild asters.
                    for (var j:int = 0; j < 12; ++j) {
                        var a:int = (j % 2 ? 7 : 325) + roll(8);
                        var b:int = y*16 + roll(13);
                        rect(a,b,3,3,0x27304a);
                        rect(a,b,3,1,roll(4) ? 0x55607c : rim);
                    }
                } else {
                    rect(11,y * 16,4,9,inks[1]);
                    rect(327,y * 16,4,9,inks[1]);
                }
            }
        }

        private function tree(x:int,y:int):void {
            rect(x+1,y+10,16,5,0x2b2440);
            rect(x+5,y+5,8,9,0x21192f);
            rect(x+8,y+6,4,7,0x8c4d47);
            rect(x+8,y+6,1,7,0xd57952);
            var leaf:Array = [0x361f3c,0x692945,0xa73d4b,0xd95545,0xf9804c,0xffb65e];
            for (var j:int = 0; j < 17; ++j) {
                var half:int = int(Math.sqrt(Math.max(0, 81 - (j-8)*(j-8))) + 1);
                var level:int = Math.min(4, int((17 - j) / 3.5));
                for (var i:int = -half; i < half; i += 2) {
                    var tone:int = Math.max(0, Math.min(5,level + roll(3) - (i > 3 ? 2 : 1)));
                    rect(x+9+i,y-9+j,2,1,leaf[tone]);
                }
            }
        }

        private function water(x:int,y:int,left:Boolean,right:Boolean,first:Boolean,last:Boolean):void {
            rect(x,y,18,16,0x1c3658);
            for (var j:int = 0; j < 9; ++j)
                rect(x+roll(14),y+roll(16),1+roll(4),1,[0x2d5582,0x397699,0x729aad][roll(3)]);
            if (left) rect(x,y,3,16,0x9e8299);
            if (right) rect(x+15,y,3,16,0x9e8299);
            if (first) {
                rect(x,y,18,4,0x281f44);
                rect(x,y,18,2,0xbda0aa);
            }
            if (last) {
                rect(x,y+12,18,4,0x281f44);
                rect(x,y+12,18,2,0xbda0aa);
            }
        }

        private function bench(x:int,y:int):void {
            rect(x,y+9,18,6,0x271d38);
            rect(x+1,y+5,2,9,0x725975);
            rect(x,y+1,18,6,0x91494e);
            rect(x,y+1,18,1,0xffa56a);
            rect(x,y+4,18,1,0x532d46);
            rect(x,y+8,18,3,0xbd684e);
            rect(x,y+8,18,1,0xffb866);
        }

        private function shelf(x:int,y:int):void {
            var cloth:Array = [0xc75e51,0xe2a35e,0x679196,0x6ea990,0x7a658c,0x995559];
            rect(x,y-5,18,20,0x28182d);
            rect(x+1,y-4,16,17,0xa65743);
            for (var i:int = 0; i < 2; ++i) {
                var yy:int = y-3+i*8;
                rect(x+2,yy,14,7,0x301e33);
                for (var j:int = 0; j < 5; ++j) {
                    var h:int = 4+roll(4);
                    rect(x+2+j*3,yy+7-h,2,h,cloth[roll(6)]);
                    rect(x+2+j*3,yy+7-h+1,2,1,0xf6c079);
                }
                rect(x+1,yy+7,16,1,0xcb804e);
            }
            rect(x,y-5,18,1,0xf6b36e);
        }

        private function table(x:int,y:int,book:Boolean):void {
            rect(x,y+1,18,13,0x182037);
            rect(x+2,y+10,14,2,0x66424a);
            rect(x+1,y,16,9,0xad6958);
            rect(x+1,y,16,2,0xf5bb76);
            rect(x+1,y+7,16,1,0xd88b60);
            if (book) {
                rect(x+5,y+1,8,5,0x674050);
                rect(x+5,y+1,8,4,0xf9dbab);
                rect(x+6,y+2,5,1,0x8f7978);
            }
        }
    }
}
