package core {
    import flash.display.DisplayObjectContainer;
    import flash.text.TextField;
    import flash.text.TextFormat;

    /** Always set the font explicitly. Flash's _sans can have no CJK glyphs. */
    public final class TextRenderer {
        public static function put(parent:DisplayObjectContainer, value:String, x:int, y:int,
                                   size:int, color:uint, width:int, height:int = 44,
                                   face:String = null, align:String = "left", wrap:Boolean = false,
                                   leading:int = 4):TextField {
            var field:TextField = new TextField();
            var format:TextFormat = new TextFormat(face || GameConfig.DEFAULT_FONT, size, color);
            format.align = align;
            format.leading = leading;
            field.defaultTextFormat = format;
            field.width = width;
            field.height = height;
            field.x = x;
            field.y = y;
            field.multiline = wrap || value.indexOf("\n") >= 0;
            field.wordWrap = wrap;
            field.selectable = false;
            field.mouseEnabled = false;
            field.text = value;
            parent.addChild(field);
            return field;
        }
    }
}
