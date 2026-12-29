-- Post-citeproc filter for docs/bibliography.{md,pdf}: flattens the csl-entry divs into plain paragraphs,
-- appends each entry's citation key, and inserts a heading whenever the key prefix (group) changes.
local groups = {
  src = "Pinned source trees",
  man = "Linux man pages",
  spec = "Specifications and standards",
  doc = "Vendor documentation",
  gh = "GitHub issues and pull requests",
  tool = "Tools",
}
local function group_of(key)
  local prefix = key:match("^(%a+):")
  return groups[prefix] or "Articles and books"
end

function Div(el)
  if el.identifier ~= "refs" then return nil end
  local out, current = {}, nil
  for _, entry in ipairs(el.content) do
    if entry.t == "Div" and entry.identifier:match("^ref%-") then
      local key = entry.identifier:sub(5)
      local g = group_of(key)
      if g ~= current then
        out[#out + 1] = pandoc.Header(2, g)
        current = g
      end
      local inlines = pandoc.Inlines {}
      for _, blk in ipairs(entry.content) do
        if blk.t == "Para" or blk.t == "Plain" then
          inlines:extend(pandoc.walk_inline(pandoc.Span(blk.content), {
            Span = function(s) return s.content end,
            SoftBreak = function() return pandoc.Space() end,
          }).content)
        end
      end
      while #inlines > 0 and inlines[#inlines].t == "Space" do inlines:remove(#inlines) end
      inlines:extend { pandoc.Space(), pandoc.Str("—"), pandoc.Space(), pandoc.Code("@" .. key) }
      out[#out + 1] = pandoc.Para(inlines)
    end
  end
  return out
end
