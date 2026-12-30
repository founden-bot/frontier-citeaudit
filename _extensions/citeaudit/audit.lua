-- Build a separate report from Pandoc's parsed citations. No file writes or network calls.
local function plain(x)
  if x == nil then return "" end
  return pandoc.utils.stringify(x):gsub("^%s+", ""):gsub("%s+$", "")
end

local function escape(s)
  return (s:gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;"):gsub('"', "&quot;"))
end

local function doi(s, link)
  local v = s:lower()
  local resolver = v:match("^https?://doi%.org/([^?#]+)") or v:match("^https?://dx%.doi%.org/([^?#]+)")
  if resolver then
    v = resolver:gsub("%%(%x%x)", function(h) return string.char(tonumber(h, 16)) end)
  elseif link then
    return nil
  else
    v = v:gsub("^doi:%s*", "")
  end
  if v:match("^10%.%d%d%d%d%d*/%S+$") then return v end
end

-- Write a new, abbreviated interchange copy. Do not copy attachments, annotations,
-- abstracts, notes, keywords, arbitrary links or any text from the manuscript.
local fields = {
  "id", "type", "author", "editor", "issued", "title", "container-title",
  "volume", "issue", "page", "publisher", "edition", "isbn", "issn"
}
local function bibtex(ref, identifier)
  local out = {}
  for _, field in ipairs(fields) do out[field] = ref[field] end
  if identifier then out.doi = pandoc.Inlines({pandoc.Str(identifier)}) end
  local m = {references = pandoc.MetaList({out})}
  return pandoc.write(pandoc.Pandoc({}, m), "bibtex", {wrap_text = "none"})
end

local function add(map, key, r)
  if not key then return end
  map[key] = map[key] or {}
  table.insert(map[key], r)
end

function Pandoc(doc)
  -- A lab can have thousands of entries in a shared library. Even with
  -- nocite: '@*', export just the records cited in this document's body.
  doc.meta.nocite = nil
  local cited, count = {}, {}
  doc.blocks:walk({Cite = function(el)
    for _, c in ipairs(el.citations) do
      if not count[c.id] then table.insert(cited, c.id) end
      count[c.id] = (count[c.id] or 0) + 1
    end
  end})
  local records, by_doi, by_title = {}, {}, {}
  for _, ref in ipairs(pandoc.utils.references(doc)) do
    local id = plain(ref.id)
    if count[id] and not records[id] then
      local field = plain(ref.doi or ref.DOI)
      local d, url = doi(field), doi(plain(ref.url or ref.URL), true)
      local r = {id = id, title = plain(ref.title), doi = d or url, flags = {}}
      records[id] = r
      if d and url and d ~= url then
        table.insert(r.flags, "Link points to a different DOI (" .. url .. ").")
      end
      if field ~= "" and not d then table.insert(r.flags, "Review the DOI format.") end
      if r.title == "" then table.insert(r.flags, "Title missing.") end
      add(by_doi, r.doi, r)
      local title = pandoc.text.lower(r.title):gsub("%s+", " ")
      if title ~= "" and r.doi then add(by_title, title, r) end
      r.bib = bibtex(ref, r.doi)
    end
  end
  for _, group in pairs(by_doi) do
    if #group > 1 then
      local ids = {}
      for _, row in ipairs(group) do table.insert(ids, row.id) end
      table.sort(ids)
      for _, row in ipairs(group) do
        table.insert(row.flags, "Same DOI under " .. table.concat(ids, ", ") .. ".")
      end
    end
  end
  for _, group in pairs(by_title) do
    local different = false
    for _, row in ipairs(group) do
      if row.doi ~= group[1].doi then different = true end
    end
    if different then
      for _, row in ipairs(group) do table.insert(row.flags, "Same title with different DOIs. Check the version.") end
    end
  end

  local flagged, others, unknown = {}, {}, {}
  for _, id in ipairs(cited) do
    local r = records[id]
    if r then
      local title = r.title == "" and "Untitled" or r.title
      local uses = count[id] == 1 and "1 citation" or (count[id] .. " citations")
      local target = #r.flags > 0 and flagged or others
      local warnings = ""
      for _, warning in ipairs(r.flags) do
        warnings = warnings .. '<p class="flag">' .. escape(warning) .. '</p>'
      end
      table.insert(target, '<li><label><input type="checkbox" class="pick" aria-label="Select ' .. escape(id) .. '">' ..
        '<span><code>' .. escape(id) .. '</code> · ' .. uses .. '<strong>' .. escape(title) .. '</strong>' ..
        escape(r.doi or "No DOI identified") .. '</span></label>' .. warnings ..
        '<details><summary>Preview BibTeX</summary><pre>' .. escape(r.bib) .. '</pre></details></li>')
    else
      table.insert(unknown, '<code>' .. escape(id) .. '</code>')
    end
  end
  local n = #flagged + #others
  local out = '<p class="total">' .. n .. (n == 1 and " reference" or " references") .. ' found · ' .. #flagged .. ' flagged</p>'
  if #unknown > 0 then
    out = out .. '<p>Keys without an entry in this render (' .. #unknown .. '): ' .. table.concat(unknown, ", ") ..
      '. Check spelling and bibliography files. These may include unresolved cross-references.</p>'
  end
  if n == 0 then
    out = out .. '<p>Use a local bibliography and cite its entries in the body, for example <code>[@Bates2015]</code>. Entries added only through <code>nocite</code> are skipped.</p>'
  else
    if #flagged > 0 then out = out .. '<h2>Review these keys</h2><ul id="flagged">' .. table.concat(flagged) .. '</ul>' end
    if #others > 0 then out = out .. '<h2>Other references</h2><ul>' .. table.concat(others) .. '</ul>' end
  end
  doc.meta.bibliography, doc.meta.references = nil, nil
  doc.blocks = {pandoc.RawBlock("html", out)}
  return doc
end
