package core {
    import characters.PlayerCharacter;

    /** One coordinate system for keyboard movement, click paths and adjacent interactions. */
    public final class GridWorld {
        public var room:String;
        public var data:Object;
        public var points:Array = [];
        public var player:PlayerCharacter;
        public var width:int;
        public var height:int;
        private var faced:Object;

        public function GridWorld(name:String, actor:PlayerCharacter) {
            room = name;
            data = StoryData.events.places[name];
            player = actor;
            width = data.tiles[0].length;
            height = data.tiles.length;
            player.x = data.start[0];
            player.y = data.start[1];
            for (var y:int = 0; y < height; ++y) {
                for (var x:int = 0; x < width; ++x) {
                    var symbol:String = tile(x, y);
                    var spec:Array = data.points[symbol];
                    if (spec) points.push({x:x, y:y, icon:symbol, label:spec[0], action:spec[1]});
                }
            }
        }

        public function tile(x:int, y:int):String {
            return x < 0 || y < 0 || x >= width || y >= height ? "#" : data.tiles[y].charAt(x);
        }

        public function passable(x:int, y:int):Boolean {
            var ch:String = tile(x, y);
            return ch == "." || ch == "@";
        }

        public function step(dx:int, dy:int):Boolean {
            if (Math.abs(dx) + Math.abs(dy) != 1) return false;
            faced = pointAt(player.x + dx, player.y + dy);
            if (!passable(player.x + dx, player.y + dy)) return false;
            player.x += dx;
            player.y += dy;
            return true;
        }

        public function pointAt(x:int, y:int):Object {
            for each (var point:Object in points)
                if (point.x == x && point.y == y) return point;
            return null;
        }

        public function nearby():Object {
            if (faced && Math.abs(faced.x - player.x) + Math.abs(faced.y - player.y) == 1) return faced;
            for each (var point:Object in points)
                if (Math.abs(point.x - player.x) + Math.abs(point.y - player.y) == 1) return point;
            return null;
        }

        /** Breadth first search ends on the floor, or one step short of an object. */
        public function pathTo(tx:int, ty:int):Array {
            var radius:int = pointAt(tx, ty) ? 1 : 0;
            if (!radius && !passable(tx, ty)) return null;
            var visited:Object = {};
            var queue:Array = [{x:player.x, y:player.y, prev:null}];
            visited[player.y * width + player.x] = true;
            for (var i:int = 0; i < queue.length; i++) {
                var cell:Object = queue[i];
                if (Math.abs(cell.x - tx) + Math.abs(cell.y - ty) == radius) {
                    var path:Array = [];
                    while (cell.prev) {
                        path.unshift({x:cell.x, y:cell.y});
                        cell = cell.prev;
                    }
                    return path;
                }
                for each (var dir:Array in [[0,-1],[1,0],[0,1],[-1,0]]) {
                    var x:int = cell.x + dir[0];
                    var y:int = cell.y + dir[1];
                    if (passable(x, y) && !visited[y * width + x]) {
                        visited[y * width + x] = true;
                        queue.push({x:x, y:y, prev:cell});
                    }
                }
            }
            return null;
        }
    }
}
