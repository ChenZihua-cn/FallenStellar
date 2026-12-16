package scenes {
    import ui.MapInterface;

    /** The three locations share navigation and lifecycle, with their own JSON layouts. */
    public final class SchoolCampus extends BaseScene {
        public var view:MapInterface;

        public function SchoolCampus() { super(); }

        override public function onEnter(data:Object = null):void {
            super.onEnter(data);
            view = new MapInterface(data.send, data.game, data.message, data.music);
            addChild(view);
        }

        override public function update():void { view.tick(); }
    }
}
