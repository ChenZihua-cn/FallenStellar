package {
    import flash.display.Sprite;
    import flash.display.StageScaleMode;
    import flash.events.Event;
    import core.GameEngine;

    [SWF(width="1080", height="680", frameRate="30", backgroundColor="#101529")]
    public class Main extends Sprite {
        public function Main() {
            if (stage) init();
            else addEventListener(Event.ADDED_TO_STAGE, init);
        }

        private function init(e:Event = null):void {
            removeEventListener(Event.ADDED_TO_STAGE, init);
            stage.scaleMode = StageScaleMode.SHOW_ALL;
            var game:GameEngine = GameEngine.getInstance();
            addChild(game);
            game.initialize();
        }
    }
}
