package ui {
    import core.GameConfig;
    import core.TextRenderer;
    import flash.display.Sprite;
    import flash.events.MouseEvent;
    import flash.text.TextField;

    /** All visible content is typeset. The transparent rectangles only extend click targets. */
    public class Page extends BaseUIComponent {
        public static const INK:uint = GameConfig.COLOR_TEXT;
        public static const SUN:uint = GameConfig.COLOR_HIGHLIGHT;
        public static const SEA:uint = GameConfig.MINT;
        public static const ROSE:uint = GameConfig.PINK;
        public static const DIM:uint = GameConfig.MUTED;
        public static const LINE:uint = GameConfig.RULE;
        public static const MONO:String = GameConfig.MONO;
        public static const BOOK:String = GameConfig.SERIF;

        public var send:Function;
        protected var film:GlyphScreen;
        private var isolated:Boolean;
        private var savedVisibility:Array;
        private var typing:TextField;
        private var full:String;
        private var choices:Array = [];
        private var pointer:TextField;
        private var current:int = 0;

        public function Page(callback:Function) {
            super(1080, 680);
            send = callback;
        }

        public function backdrop(asset:String = "studio", shade:String = "flat", late:Boolean = false):void {
            film = new GlyphScreen(asset, shade, late);
            addChildAt(film, 0);
        }

        public function inspect(value:Boolean):void {
            if (!film || isolated == value) return;
            isolated = value;
            if (value) savedVisibility = [];
            for (var i:int = 1; i < numChildren; i++) {
                if (value) savedVisibility[i] = getChildAt(i).visible;
                getChildAt(i).visible = value ? false : savedVisibility[i];
            }
            film.clean = value;
        }

        public function get inspecting():Boolean { return isolated; }

        public function navigate(actions:RegExp):void {
            for (var i:int = 0; i < numChildren; ++i)
                if (getChildAt(i) is Sprite && actions.test(getChildAt(i).name)) choices.push(getChildAt(i));
            if (choices.length) {
                pointer = label("◆", 0, 0, 17, SUN, 28);
                selectNext(0);
            }
        }

        public function selectNext(step:int):void {
            if (!choices.length) return;
            current = (current + step + choices.length) % choices.length;
            var item:Sprite = choices[current];
            pointer.x = item.x - 26;
            pointer.y = item.y + 3;
            for each (var buttonItem:Sprite in choices)
                TextField(buttonItem.getChildAt(0)).textColor = buttonItem == item ? SUN : INK;
        }

        public function get selection():String { return choices.length ? choices[current].name : null; }

        public function label(value:String, x:int, y:int, size:int = 18, color:uint = 0xF6F1DB,
                              width:int = 960, face:String = null, height:int = 48,
                              align:String = "left"):TextField {
            return TextRenderer.put(this, value, x, y, size, color, width, height, face, align);
        }

        public function paragraph(value:String, x:int, y:int, width:int, height:int, size:int = 19,
                                  tint:uint = 0xF6F1DB, animate:Boolean = false):TextField {
            var field:TextField = TextRenderer.put(this, value, x, y, size, tint, width, height,
                null, "left", true, 8);
            if (animate) {
                typing = field;
                full = value;
                typing.text = "";
            }
            return field;
        }

        public function line(y:int, x:int = 50, width:int = 980):void {
            label(new Array(160).join("─"), x, y - 13, 15, LINE, width, null, 28);
        }

        public function button(action:String, caption:String, x:int, y:int, width:int, tint:uint = 0x8BDFD5,
                               size:int = 18, height:int = 38, align:String = "left"):Sprite {
            var item:Sprite = new Sprite();
            item.x = x;
            item.y = y;
            item.name = action;
            item.graphics.beginFill(0, 0);
            item.graphics.drawRect(0, 0, width, height);
            item.graphics.endFill();
            item.buttonMode = true;
            item.mouseChildren = false;
            item.tabEnabled = false;
            var f:TextField = TextRenderer.put(item, caption, 0, 0, size, tint, width, height, null, align);
            item.addEventListener(MouseEvent.MOUSE_OVER, function(e:MouseEvent):void {
                f.textColor = 0xFFFFFF;
                f.y = -2;
            });
            item.addEventListener(MouseEvent.MOUSE_OUT, function(e:MouseEvent):void {
                f.textColor = tint;
                f.y = 0;
            });
            item.addEventListener(MouseEvent.CLICK, function(e:MouseEvent):void { send(action); });
            addChild(item);
            return item;
        }

        public function header(title:String, tag:String, back:String = "返回"):void {
            label(tag, 53, 34, 16, SUN, 780, MONO);
            label(title, 50, 66, 36, INK, 850, BOOK, 64);
            button("back", "[ Esc ]  " + back, 833, 50, 194, DIM, 17, 38, "right");
            line(139);
        }

        public function finishTyping():Boolean {
            if (!typing) return false;
            typing.text = full;
            typing = null;
            return true;
        }

        public function tick():void {
            if (film) film.tick();
            if (typing) {
                typing.text = full.substr(0, typing.length + 1);
                if (typing.length >= full.length) finishTyping();
            }
        }
    }
}
