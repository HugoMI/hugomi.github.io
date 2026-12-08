-- This filter runs only on the root-level CV page.
function Div(block)
  if block.classes:includes("public-cv") then
    local path = "documents/public-cv.pdf"
    local file = io.open(quarto.project.directory .. "/" .. path, "rb")
    if file then
      file:close()
      local link = pandoc.Link("Download CV (PDF)", path, "",
        pandoc.Attr("", {"action", "primary"}, {download = "Hugo-Martinez-Ibarra-CV.pdf"}))
      return pandoc.Para({link})
    end
  end
end
