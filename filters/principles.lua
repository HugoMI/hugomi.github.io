-- Render the same canonical artwork in ordinary HTML and in the cycle.
local root = quarto.project.directory
local function read(path)
  local file = assert(io.open(root .. "/" .. path, "rb"))
  local content = file:read("*a")
  file:close()
  return content
end

local registry = pandoc.json.decode(read("_data/principles.json"))
local by_id = {}
for _, p in ipairs(registry) do
  by_id[p.id] = p
  p.symbol = read(p.asset):match("^%s*(.-)%s*$")
end

local function principle(id)
  return assert(by_id[id], "Unknown principle '" .. id .. "' in " .. quarto.doc.input_file)
end

local function site_link(path)
  local offset = (quarto.project.offset or "."):gsub("\\", "/")
  return (offset == "" and "." or offset) .. "/" .. path:gsub("%.qmd$", ".html")
end

local function credo_link(p)
  return site_link("philosophy.html") .. "#" .. p.id
end

local function parent_section()
  local input = pandoc.path.make_relative(quarto.doc.input_file, root):gsub("\\", "/")
  for _, p in ipairs(registry) do
    local directory = p.destination:match("^(.-/)index%.qmd$")
    if input == p.destination or (directory and input:sub(1, #directory) == directory) then
      return p
    end
  end
end

local function overview()
  local cells = {}
  for _, p in ipairs(registry) do
    cells[#cells + 1] = ([[
      <section data-principle="%s">
        <div class="principle-mark">%s<span>%s</span></div>
        <h3><a href="%s">%s</a></h3>
        <p class="principle-pair">%s</p>
        <p>%s</p>
        <a class="section-link" href="%s">%s</a>
      </section>]]):format(p.id, p.symbol, p.numeral, credo_link(p), p.name,
        p.subtitle, p.summary, site_link(p.destination), p.section)
  end
  return '<div class="principles">' .. table.concat(cells) .. '</div>'
end

local function tags(ids)
  if not ids or #ids == 0 then return nil end
  local links = {}
  for i, value in ipairs(ids) do
    local p = principle(pandoc.utils.stringify(value))
    local label = i == 1 and "Primary principle" or "Complementary principle"
    links[#links + 1] = ([[
      <a class="principle-tag" data-principle="%s" href="%s">%s<span class="visually-hidden">%s: </span>%s</a>]]
    ):format(p.id, credo_link(p), p.symbol, label, p.name)
  end
  return pandoc.RawBlock("html", '<div class="principle-tags">' .. table.concat(links) .. '</div>')
end

local function cycle()
  local parts = {[[<figure class="intellectual-cycle"><div class="cycle-board">
    <svg class="cycle-drawing" xmlns="http://www.w3.org/2000/svg" viewBox="0 0 400 400"
         role="img" aria-labelledby="cycle-title" aria-describedby="cycle-description">
    <title id="cycle-title">The continuous intellectual cycle</title>
    <desc id="cycle-description">Mathematics is at the centre. Clockwise arrows lead from Knowledge at the top to Discovery on the right, Application at the bottom, Transmission on the left, and back to Knowledge. Each node links to its explanation.</desc>
    <defs><marker id="cycle-arrowhead" viewBox="0 0 8 8" refX="7" refY="4" markerWidth="6" markerHeight="6" orient="auto"><path d="M0 0 L8 4 L0 8 Z"/></marker></defs>]]}
  for i = 1, #registry do
    parts[#parts + 1] = ([[
      <path class="cycle-arrow" aria-hidden="true" transform="rotate(%d 200 200)"
            d="M255 77 A135 135 0 0 1 323 145" marker-end="url(#cycle-arrowhead)"/>]]):format((i - 1) * 90)
  end
  parts[#parts + 1] = [[<text class="cycle-centre" x="200" y="200" dominant-baseline="central">Mathematics</text></svg>]]
  -- Native HTML links support keyboard navigation and Quarto's URL normalization.
  local centres = {{200, 65}, {335, 200}, {200, 335}, {65, 200}}
  for i, p in ipairs(registry) do
    parts[#parts + 1] = ([[
      <a class="cycle-node" data-principle="%s" href="#%s" aria-label="%s — %s"
         style="left:%g%%;top:%g%%">
        <svg xmlns="http://www.w3.org/2000/svg" viewBox="-55 -55 110 110" aria-hidden="true" focusable="false">
          <circle r="52"/><text class="cycle-numeral" y="-28">%s</text>
          %s
          <text class="cycle-name" y="32">%s</text>
        </svg>
      </a>]]):format(p.id, p.id, p.name, p.subtitle, centres[i][1] / 4, centres[i][2] / 4,
          p.numeral, p.symbol:gsub("<svg ", '<svg x="-16" y="-20" width="32" height="32" ', 1), p.name)
  end
  parts[#parts + 1] = [[</div><figcaption>Four ways to enter mathematical work. Each symbol links to its principle.</figcaption></figure>]]
  return table.concat(parts)
end

local function chooser()
  local options = {'<option value="">All principles</option>'}
  for _, p in ipairs(registry) do
    options[#options + 1] = ('<option value="%s">%s</option>'):format(p.id, p.name)
  end
  return '<label class="principle-chooser" hidden>Show contributions for <select aria-controls="contribution-links">'
    .. table.concat(options) .. '</select></label>'
end

function Pandoc(doc)
  local section = parent_section()
  if section then
    local identifier = ('<a class="section-identity" data-principle="%s" href="%s">%s<span>%s · %s</span></a>')
      :format(section.id, credo_link(section), section.symbol, section.numeral, section.name)
    doc.meta["section-identity"] = pandoc.MetaInlines{pandoc.RawInline("html", identifier)}
  end

  local entries = {}
  for _, entry in ipairs(doc.meta["principle-entries"] or {}) do
    entries[pandoc.utils.stringify(entry.anchor)] = entry
  end
  doc = doc:walk({
    Div = function(div)
      if div.classes:includes("principle-overview") then return pandoc.RawBlock("html", overview()) end
      if div.classes:includes("cycle-figure") then return pandoc.RawBlock("html", cycle()) end
      if div.classes:includes("principle-filter") then return pandoc.RawBlock("html", chooser()) end
      if div.classes:includes("contribution-heading") then
        local anchor = div.attributes.entry
        local entry = assert(entries[anchor], "Missing principle-entries record: " .. anchor)
        return {pandoc.Header(tonumber(div.attributes.level) or 2, entry.title, pandoc.Attr(anchor)), tags(entry.principles)}
      end
    end,
    Header = function(heading)
      if heading.classes:includes("credo-principle") or heading.classes:includes("design-principle") then
        local p = principle(heading.identifier)
        local mark = ('<span class="credo-mark" data-principle="%s">%s<span>%s</span></span>')
          :format(p.id, p.symbol, p.numeral)
        heading.content:insert(1, pandoc.RawInline("html", mark))
        if heading.classes:includes("credo-principle") then
          return {heading, pandoc.Para{pandoc.Strong(p.description)}}
        end
        return heading
      end
    end
  })
  local classification = tags(doc.meta.principles)
  if classification then doc.blocks:insert(1, classification) end
  return doc
end
