// The SVG files are the tile registry. Display a crop of each original drawing.
async function enableTileInspector() {
  const inspector = document.getElementById("tile-inspector");
  const row = inspector.querySelector('[name="row"]');
  const column = inspector.querySelector('[name="column"]');
  const crops = inspector.querySelectorAll(".tile-crop");
  const colours = inspector.querySelectorAll(".tile-colours");
  const mosaics = await Promise.all(["light", "dark"].map(async (mode, i) => {
    const url = document.getElementById("study-" + mode).src;
    const response = await fetch(url);
    if (!response.ok) throw new Error("Could not load the " + mode + " mosaic.");
    const doc = new DOMParser().parseFromString(await response.text(), "image/svg+xml");
    const source = doc.documentElement;
    const image = crops[i].querySelector("image");
    image.setAttribute("href", url);
    image.setAttribute("width", source.getAttribute("width"));
    image.setAttribute("height", source.getAttribute("height"));
    return doc;
  }));

  function showTile() {
    for (const [i, doc] of mosaics.entries()) {
      const bounds = doc.querySelector("clipPath rect");
      const width = Number(bounds.getAttribute("width"));
      const height = Number(bounds.getAttribute("height"));
      const x = (Number(column.value) - 1) * width;
      const y = (Number(row.value) - 1) * height;
      const tile = doc.querySelector('g[transform="translate(' + x + ' ' + y + ')"]');
      const use = tile.querySelector("use");
      crops[i].setAttribute("viewBox", [x, y, width, height].join(" "));
      colours[i].textContent = "Ground " + tile.querySelector("rect").getAttribute("fill")
        + "\nStroke " + use.parentElement.getAttribute("stroke");

      // Both editions use the same paths and transformations.
      if (i === 0) {
        const path = doc.getElementById(use.getAttribute("href").slice(1));
        const turn = use.transform.baseVal.getItem(0).angle;
        inspector.querySelector("#tile-transform").textContent =
          "Row " + row.value + ", column " + column.value + " · " + path.id
          + " · " + turn + "° clockwise · Offset (" + x + ", " + y + ") · Stroke width "
          + path.getAttribute("stroke-width");
        inspector.querySelector("#tile-path").textContent = path.getAttribute("d").trim().replace(/\s+/g, " ");
      }
    }
  }
  showTile();
  inspector.addEventListener("change", showTile);
  inspector.hidden = false;
}

enableTileInspector().catch(console.warn);
