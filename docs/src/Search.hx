import js.Browser.document;
import js.html.Element;
import js.html.InputElement;
using StringTools;

class Search {
    static function main():Void {
        final input:InputElement = cast document.getElementById("search");
        final status = document.getElementById("search-status");
        final rows = document.querySelectorAll("#pages li");
        document.getElementById("search-ui").hidden = false;

        function update():Void {
            final query = input.value.toLowerCase().trim();
            final words = query == "" ? [] : ~/\s+/g.split(query);
            var count = 0;
            for (i in 0...rows.length) {
                final row:Element = cast rows.item(i);
                final text = row.getAttribute("data-search").toLowerCase();
                final matches = Lambda.foreach(words, word -> text.indexOf(word) >= 0);
                row.hidden = !matches;
                if (matches) count++;
            }
            status.textContent = query == "" ? "" : '$count matching pages';
        }
        input.addEventListener("input", _ -> update());
        update();
    }
}
