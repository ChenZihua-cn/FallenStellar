package ui {
    import core.NarrativeEngine;
    import core.StoryData;

    public final class Broadcast extends Page {
        public function Broadcast(send:Function, game:NarrativeEngine, ending:String = "", review:Boolean = false) {
            super(send);
            var art:String = StoryData.cast.indexOf(ending) >= 0 ? ending : "studio";
            backdrop(art, "right", true);
            if (ending) {
                var entry:Array = StoryData.events.endings[ending];
                label("FALLEN STELLAR    /    END  0" + (StoryData.endings.indexOf(ending) + 1), 608, 59, 16, SEA, 429, MONO);
                label(entry[0], 602, 109, 35, SUN, 445, BOOK, 64);
                line(185, 608, 412);
                paragraph(entry[1], 608, 211, 430, 337, 19, INK, true);
                button("ok", review ? "Enter   回结局册" : "Enter   回到标题", 609, 552, 377, SEA, 18);
                if (!review) button("again", "R   重选直播搭档", 609, 609, 374, SUN, 18);
                label("19 : 07    /    OFF AIR", 53, 606, 16, DIM, 446, MONO);
            } else {
                label("09 / 19    +    19:07    /    LIVE", 609, 51, 15, SEA, 428, MONO);
                label("最后一次直播", 605, 97, 35, INK, 441, BOOK, 62);
                paragraph("第六下钟声刚落。再过七秒，红灯就会亮起。\n最后一期，你想把话筒递给谁？", 609, 171, 424, 133, 19);
                line(308, 608, 416);
                var list:Array = game.available();
                var captions:Object = {emilia:"请艾米莉亚念出稿纸之外的话", lin:"与林弦共用一副耳机",
                    signal:"邀请整座校园补上第七声", study:"回应埋在底噪里的呼号", solo:"一个人，向秋津说晚安", time:"一起播出三封声音来信",
                    chorus:"给三个小家伙留出七秒", quiet:"播放没有一丝杂音的录音"};
                for (var i:int = 0; i < list.length; ++i)
                    button("pick:" + i, "0" + (i + 1) + "    " + captions[list[i]], 607, 333 + i * 49, 431, i ? INK : SUN, 18, 43);
                button("back", "Esc    回到标题", 54, 603, 288, INK, 16);
            }
        }
    }
}
