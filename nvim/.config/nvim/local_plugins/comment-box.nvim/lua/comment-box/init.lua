---@diagnostic disable: cast-local-type
--         ╭──────────────────────────────────────────────────────────╮
--         │                         SETTINGS                         │
--         ╰──────────────────────────────────────────────────────────╯

---@class CommentBoxConfig
local settings = {
  comment_style = "line", -- "line"|"block"|"auto"
  doc_width = 80,
  box_width = 60,
  borders = {
    top = "─",
    bottom = "─",
    left = "│",
    right = "│",
    top_left = "╭",
    top_right = "╮",
    bottom_left = "╰",
    bottom_right = "╯",
  },
  line_width = 70,
  lines = {
    line = "─",
    line_start = "─",
    line_end = "─",
    title_left = "─",
    title_right = "─",
  },
  outer_blank_lines_above = false,
  outer_blank_lines_below = false,
  inner_blank_lines = false,
  line_blank_line_above = false,
  line_blank_line_below = false,
}

--         ╭──────────────────────────────────────────────────────────╮
--         │                     LOCAL VARIABLES                      │
--         ╰──────────────────────────────────────────────────────────╯
local cat = require("comment-box.catalog")
local catalog = require("comment-box.catalog_view")
local utils = require("comment-box.utils")
local fn = vim.fn

---@type boolean
local centered_text = false
---@type boolean
local centered_box = false
---@type boolean
local centered_line = false
---@type boolean
local right_aligned_text = false
---@type boolean
local right_aligned_box = false
---@type boolean
local right_aligned_line = false
---@type boolean
local adapted = false

---@type boolean
local is_box = false

---@type number
local final_width = 0

-- Indent (string + display width) of the box being built. Set by create_box and
-- read by format_lines/set_lead_space so the box shrinks to keep its right edge
-- fixed while being pushed right by the indent.
---@type string
local box_indent = ""
---@type number
local box_indent_width = 0

---@type string, string
local lead_space_ab, lead_space_bb = "", ""

--         ╭──────────────────────────────────────────────────────────╮
--         │                          UTILS                           │
--         ╰──────────────────────────────────────────────────────────╯

-- Return the correct cursor position after a box has been created
---@param end_pos number
---@return number
local function set_cur_pos(end_pos)
  local cur_pos = end_pos + 2

  if settings.inner_blank_lines then
    cur_pos = cur_pos + 2
  end
  if settings.outer_blank_lines_above then
    cur_pos = cur_pos + 1
  end
  if settings.outer_blank_lines_below then
    cur_pos = cur_pos + 1
  end
  return cur_pos
end

---@param line string?
---@return string, number
local function get_indent(line)
  local indent = (line or ""):match("^%s*") or ""
  return indent, fn.strdisplaywidth(indent)
end

---@param str string
---@param count number
---@return string
local function rep(str, count)
  return string.rep(str, math.max(count, 0))
end

---@param lstart number
---@param lend number
---@return string
local function get_range_indent(lstart, lend)
  local line_start_pos, line_end_pos = utils.get_range(lstart, lend)
  local lines =
    vim.api.nvim_buf_get_lines(0, line_start_pos - 1, line_end_pos, false)

  for _, line in ipairs(lines) do
    if vim.trim(line) ~= "" then
      local indent = get_indent(line)
      return indent
    end
  end
  return ""
end

-- prepare each line and rewrote the table in case of wrapping lines
---@param text string[]
---@return table
local function format_lines(text)
  final_width = 0
  local url_width = 0

  for _, str in ipairs(text) do
    local url_start, url_end = utils.is_url(str)
    if url_start then
      url_width = math.max(url_width, url_end - url_start + 1)
    end
  end

  local comment_string_l, comment_string_b_start, comment_string_b_end =
    utils.get_comment_string(vim.bo.filetype)
  local comment_string = ""
  if comment_string_l ~= "" then
    comment_string = comment_string_l
  elseif comment_string_b_start ~= "" then
    comment_string = comment_string_b_start
  end
  local offset

  for pos, str in ipairs(text) do
    table.remove(text, pos)
    local _, indent_width = get_indent(str)
    if comment_string ~= "" then
      str = utils.skip_cs(
        str,
        comment_string_l,
        comment_string_b_start,
        comment_string_b_end
      )
      offset = fn.strdisplaywidth(comment_string) + 1
    else
      offset = 1
    end
    str = vim.trim(str)
    table.insert(text, pos, str)
    local str_width = fn.strdisplaywidth(str)
    if str_width == nil then
      str_width = 0
    end

    if is_box then
      -- box_indent_width shrinks the box so its right edge stays put when indented.
      local box_cap =
        math.max(url_width, settings.box_width - offset - box_indent_width)
      if adapted then
        if
          str_width
          >= math.max(url_width, settings.doc_width - offset - box_indent_width)
        then
          final_width = box_cap
        elseif str_width > final_width and final_width < box_cap then
          final_width = str_width + 2
        end
      else
        final_width = box_cap
      end
    else
      final_width =
        math.max(url_width, settings.line_width - offset - indent_width)
    end

    if str_width > final_width then
      local to_insert = utils.wrap(str, final_width)
      for ipos, st in ipairs(to_insert) do
        table.insert(text, pos + ipos, st)
      end
      table.remove(text, pos)
    end
  end
  return text
end

-- Set the symbols used to draw the box
---@param choice number?
---@return table
local function set_borders(choice)
  choice = tonumber(choice) or 0
  local borders
  if choice == 0 then
    borders = settings.borders
  else
    borders = cat.boxes[choice] or settings.borders
  end
  return borders
end

-- Set the symbols used to draw the line
---@param choice number?
---@return table
local function set_line(choice)
  choice = tonumber(choice) or 0
  local symbols
  if choice == 0 then
    symbols = settings.lines
  else
    symbols = cat.lines[choice] or settings.lines
  end
  return symbols
end

---@param comment_style string
---@return string, string
local function set_lead_space(comment_style)
  lead_space_ab = " "
  lead_space_bb = " "
  local comment_string_l, comment_string_b_start, _ =
    utils.get_comment_string(vim.bo.filetype)

  local comment_string
  if comment_style == "block" then
    comment_string = comment_string_b_start
  else
    comment_string = comment_string_l
  end
  -- Center/right-align using the pre-indent box width (final_width +
  -- box_indent_width) so the right edge stays fixed; the indent then shifts the
  -- whole box right while the box itself was already shrunk to compensate.
  local full_width = final_width + box_indent_width
  if centered_box then
    lead_space_bb = string.rep(
      " ",
      math.floor(
        (settings.doc_width - full_width) / 2
          - fn.strdisplaywidth(comment_string)
          + 0.5
      )
    )
  end
  if right_aligned_box then
    lead_space_bb = string.rep(
      " ",
      settings.doc_width - full_width - fn.strdisplaywidth(comment_string) - 2
    )
  end

  return lead_space_ab, lead_space_bb
end

---@param comment_style string
---@param comment_string_l string
---@param comment_string_b_start string
---@return string
local function normalize_comment_style(
  comment_style,
  comment_string_l,
  comment_string_b_start
)
  if comment_string_l == "" and comment_string_b_start ~= "" then
    return "block"
  end
  if comment_string_b_start == "" and comment_string_l ~= "" then
    return "line"
  end
  return comment_style
end

---@param comment_string_b_start string
---@return string
local function get_block_row_comment_string(comment_string_b_start)
  local cs_len = fn.strdisplaywidth(comment_string_b_start)
  if cs_len <= 1 then
    return ""
  end

  local comment_string_int_row = " " .. comment_string_b_start:sub(2, 2)
  if cs_len > 2 then
    comment_string_int_row = comment_string_int_row
      .. string.rep(" ", cs_len - 2)
  end
  return comment_string_int_row
end

---@param use_line_comment boolean
---@param comment_string_l string
---@param comment_string_b_start string
---@return string
local function get_row_comment_string(
  use_line_comment,
  comment_string_l,
  comment_string_b_start
)
  if use_line_comment and comment_string_l ~= "" then
    return comment_string_l
  end
  return get_block_row_comment_string(comment_string_b_start)
end

--         ╭──────────────────────────────────────────────────────────╮
--         │                           CORE                           │
--         ╰──────────────────────────────────────────────────────────╯

-- Return the selected text formatted
---@param lstart number
---@param lend number
---@return string[]
local function get_formatted_text(lstart, lend)
  local line_start_pos, line_end_pos = utils.get_range(lstart, lend)
  local text =
    vim.api.nvim_buf_get_lines(0, line_start_pos - 1, line_end_pos, false)
  return format_lines(text)
end

-- Return the raw text
---@param lstart number
---@param lend number
---@return string[]
local function get_text(lstart, lend)
  local line_start_pos, line_end_pos = utils.get_range(lstart, lend)
  local text =
    vim.api.nvim_buf_get_lines(0, line_start_pos - 1, line_end_pos, false)
  local comment_string_l, comment_string_b_start, comment_string_b_end =
    utils.get_comment_string(vim.bo.filetype)
  local comment_string_b_row =
    get_block_row_comment_string(comment_string_b_start)

  if vim.trim(text[1] or "") == comment_string_b_start then
    table.remove(text, 1)
  end
  if vim.trim(text[#text] or "") == comment_string_b_end then
    table.remove(text)
  end

  local result = {}

  for i, str in ipairs(text) do
    str = str:gsub("^%s*", "")
    for _, comment_string in ipairs({
      vim.trim(comment_string_b_row),
      vim.trim(comment_string_l),
    }) do
      if
        comment_string ~= "" and str:sub(1, #comment_string) == comment_string
      then
        str = str:gsub(vim.pesc(comment_string), "", 1)
        break
      end
    end
    -- Remove every spaces, non alphanumeric and | characters at the beginning of the string
    str = str:gsub("^[^%w|(){}!,.;:?]+", "")
    -- Remove every spaces, non alphanumeric and | characters at the end of the string
    str = str:gsub("[^%w|(){}!,.;:?]+$", "")
    if str ~= "" then
      table.insert(result, str)
    else
      if i > 1 and i < #text then
        table.insert(result, " ")
      end
    end
  end
  return result
end

-- Build the box
---@param choice number?
---@param lstart number
---@param lend number
---@return table
local function create_box(choice, lstart, lend)
  is_box = true
  -- Indent the box to match the selected region; must be set before
  -- get_formatted_text so format_lines shrinks the box accordingly.
  box_indent = get_range_indent(lstart, lend)
  box_indent_width = fn.strdisplaywidth(box_indent)
  local text = get_formatted_text(lstart, lend)

  local filetype = vim.bo.filetype
  local comment_string_l, comment_string_b_start, comment_string_b_end =
    utils.get_comment_string(filetype)

  local comment_style = settings.comment_style
  comment_style = normalize_comment_style(
    comment_style,
    comment_string_l,
    comment_string_b_start
  )

  local comment_string_int_row = get_row_comment_string(
    comment_style == "line",
    comment_string_l,
    comment_string_b_start
  )

  -- ╓                                                       ╖
  -- ║ Deal with the two ways to declare transparent borders ║
  -- ╙                                                       ╜

  local borders = set_borders(choice)
  local trail = " "

  if borders.top_left == "" then
    borders.top_left = " "
  end
  if borders.bottom_left == "" then
    borders.bottom_left = " "
  end
  if borders.top_right == " " then
    borders.top_right = ""
  end
  if borders.bottom_right == " " then
    borders.top_right = ""
  end
  if borders.top == "" then
    borders.top = " "
  end
  if borders.bottom == "" then
    borders.bottom = " "
  end
  if borders.right == " " or borders.right == "" then
    borders.right = ""
    trail = ""
  end
  if borders.left == "" then
    borders.left = " "
  end
  if borders.top == " " and borders.top_right == "" then
    borders.top = ""
  end
  if borders.bottom == " " and borders.bottom_right == "" then
    borders.bottom = ""
  end

  lead_space_ab, lead_space_bb = set_lead_space(comment_style)
  if borders.top_right == "" and borders.top == "" then
    lead_space_ab = ""
    if borders.top_left == " " then
      borders.top_left = ""
      lead_space_bb = ""
    end
  end
  if borders.bottom_right == "" and borders.bottom == "" then
    lead_space_ab = ""
    if borders.bottom_left == " " then
      borders.bottom_left = ""
      lead_space_bb = ""
    end
  end

  local ext_top_row = string.format(
    "%s%s%s%s%s%s",
    box_indent,
    comment_string_int_row,
    lead_space_bb,
    borders.top_left,
    string.rep(borders.top, final_width),
    borders.top_right
  )

  local ext_bottom_row = string.format(
    "%s%s%s%s%s%s",
    box_indent,
    comment_string_int_row,
    lead_space_bb,
    borders.bottom_left,
    string.rep(borders.bottom, final_width),
    borders.bottom_right
  )

  local inner_blank_line = string.format(
    "%s%s%s%s%s%s",
    box_indent,
    comment_string_int_row,
    lead_space_bb,
    borders.left,
    string.rep(trail, final_width),
    borders.right
  )

  local int_row = ""
  local lines = {}

  if settings.outer_blank_lines_above then
    table.insert(lines, "")
  end

  if comment_style == "block" or (comment_style == "auto") then
    table.insert(lines, box_indent .. comment_string_b_start)
  end

  table.insert(lines, ext_top_row)

  if settings.inner_blank_lines then
    table.insert(lines, inner_blank_line)
  end

  if centered_text or right_aligned_text then
    -- ╓                                   ╖
    -- ║ If text centered or right aligned ║
    -- ╙                                   ╜

    for _, line in pairs(text) do
      local start_pad, end_pad =
        utils.get_pad(line, centered_text, right_aligned_text, final_width)

      lead_space_ab, lead_space_bb = set_lead_space(comment_style)
      if borders.right == "" and line == "" then
        lead_space_ab = ""
        if borders.left == " " or borders.left == "" then
          lead_space_bb = ""
          borders.left = ""
        end
      end

      int_row = string.format(
        "%s%s%s%s%s%s%s%s",
        box_indent,
        comment_string_int_row,
        lead_space_bb,
        borders.left,
        string.rep(lead_space_ab, start_pad),
        line,
        string.rep(trail, end_pad),
        borders.right
      )

      table.insert(lines, int_row)
    end
  else
    -- ╓                        ╖
    -- ║ If text left justified ║
    -- ╙                        ╜

    for _, line in pairs(text) do
      local offset = 1

      if not centered_box and line:find("^\t") then
        offset = 0
      end

      local pad = final_width - fn.strdisplaywidth(line) - offset

      lead_space_ab, lead_space_bb = set_lead_space(comment_style)
      trail = " "
      if borders.right == "" and line == "" then
        lead_space_ab = ""
        trail = ""
        pad = 0
        if borders.left == " " or borders.left == "" then
          lead_space_bb = ""
          borders.left = ""
        end
      end

      int_row = string.format(
        "%s%s%s%s%s%s%s%s",
        box_indent,
        comment_string_int_row,
        lead_space_bb,
        borders.left,
        lead_space_ab,
        line,
        string.rep(trail, pad),
        borders.right
      )

      table.insert(lines, int_row)
    end
  end

  if settings.inner_blank_lines then
    table.insert(lines, inner_blank_line)
  end

  table.insert(lines, ext_bottom_row)

  if comment_style == "block" or (comment_style == "auto") then
    table.insert(lines, box_indent .. comment_string_b_end)
  end

  if settings.outer_blank_lines_below then
    table.insert(lines, "")
  end

  return lines
end

-- Remove a box or a titled line
---@param lstart number
---@param lend number
local function remove(lstart, lend)
  local filetype = vim.bo.filetype
  local comment_string_l, comment_string_b_start, comment_string_b_end =
    utils.get_comment_string(filetype)

  local result = get_text(lstart, lend)
  local indent = get_range_indent(lstart, lend)
  local comment_style = "line"
  -- If the language has no single line comment:
  if comment_string_l == "" and comment_string_b_start ~= "" then
    comment_style = "block"
  end

  local comment_string_int_row = get_row_comment_string(
    comment_style == "line",
    comment_string_l,
    comment_string_b_start
  )

  local lines = {}
  if comment_style == "block" then
    table.insert(lines, indent .. comment_string_b_start)
  end

  local row = ""
  for _, line in pairs(result) do
    if line ~= "" then
      row = string.format("%s%s%s%s", indent, comment_string_int_row, " ", line)
      table.insert(lines, row)
    end
  end

  if comment_style == "block" then
    table.insert(lines, indent .. comment_string_b_end)
  end

  local line_start_pos, line_end_pos = utils.get_range(lstart, lend)
  vim.api.nvim_buf_set_lines(0, line_start_pos - 1, line_end_pos, false, lines)
end

-- yank the content of a box or titled line
---@param lstart number
---@param lend number
local function yank(lstart, lend)
  local tab_text = get_text(lstart, lend)
  local tab_text_to_str = table.concat(tab_text, "\n")

  ---@diagnostic disable-next-line: param-type-mismatch
  fn.setreg("+", tab_text_to_str .. "\n", "l")
end

-- Build a line
---@param choice number?
---@return string[]
local function create_line(choice)
  is_box = false

  local filetype = vim.bo.filetype
  local comment_string_l, comment_string_b_start, comment_string_b_end =
    utils.get_comment_string(filetype)

  local offset = 0
  local comment_style = settings.comment_style
  comment_style = normalize_comment_style(
    comment_style,
    comment_string_l,
    comment_string_b_start
  )

  local use_line_comment = comment_style == "line" or comment_style == "auto"
  local comment_string_int_row = get_row_comment_string(
    use_line_comment,
    comment_string_l,
    comment_string_b_start
  )
  if use_line_comment then
    offset = fn.strdisplaywidth(comment_string_l)
  else
    offset = fn.strdisplaywidth(comment_string_b_start)
  end

  local indent, indent_width = get_indent(vim.api.nvim_get_current_line())
  local symbols = set_line(choice)
  local base_line_width = settings.line_width
  local min_line_width = fn.strdisplaywidth(symbols.line_start)
    + fn.strdisplaywidth(symbols.line_end)
  local max_line_width = math.max(settings.doc_width + offset, min_line_width)
  if base_line_width > max_line_width then
    base_line_width = max_line_width
  end

  local line_width = base_line_width - indent_width
  if line_width < min_line_width then
    line_width = min_line_width
  end

  -- `offset` is the comment-string width (e.g. 1 for `#`). The rendered prefix is
  -- the comment string plus one mandatory space (`# `), so its width is offset+1.
  -- line_width counts the content only; the prefix sits on top of it, and centering
  -- / right-alignment positions the content within doc_width after the prefix.
  local prefix_width = offset + 1
  local lead_space = " "
  if centered_line then
    lead_space = " "
      .. rep(
        " ",
        math.floor((settings.doc_width - prefix_width - base_line_width) / 2)
      )
  elseif right_aligned_line then
    lead_space = " "
      .. rep(" ", settings.doc_width - prefix_width - base_line_width)
  end

  local line = {}
  if settings.line_blank_line_above then
    table.insert(line, "")
  end

  if comment_style == "block" then
    table.insert(line, indent .. comment_string_b_start)
  end

  table.insert(
    line,
    string.format(
      "%s%s%s%s%s%s",
      indent,
      comment_string_int_row,
      lead_space,
      symbols.line_start,
      rep(
        symbols.line,
        line_width
          - fn.strdisplaywidth(symbols.line_start)
          - fn.strdisplaywidth(symbols.line_end)
      ),
      symbols.line_end
    )
  )

  if comment_style == "block" then
    table.insert(line, indent .. comment_string_b_end)
  end

  if settings.line_blank_line_below then
    table.insert(line, "")
  end
  return line
end

---@param choice number?
---@param lstart number
---@param lend number
---@return string[]
local function create_titled_line(choice, lstart, lend)
  is_box = false
  local filetype = vim.bo.filetype
  local comment_string_l, comment_string_b_start, comment_string_b_end =
    utils.get_comment_string(filetype)
  local offset = fn.strdisplaywidth(comment_string_l) + 1
  local line_start_pos = utils.get_range(lstart, lend)
  local raw_line =
    vim.api.nvim_buf_get_lines(0, line_start_pos - 1, line_start_pos, false)[1]
  local indent, indent_width = get_indent(raw_line)
  local base_line_width = settings.line_width
  local max_line_width = settings.doc_width - offset - indent_width
  if max_line_width < 0 then
    max_line_width = 0
  end
  if base_line_width > max_line_width + indent_width then
    base_line_width = max_line_width + indent_width
  end

  local line_width = base_line_width - indent_width
  if line_width < 0 then
    line_width = 0
  end

  local text = get_formatted_text(lstart, lend)
  if text[1] == "" then
    local line = create_line(choice)
    return line
  end

  local symbols = set_line(choice)
  local title_width = fn.strdisplaywidth(text[1])
  local fixed_width = fn.strdisplaywidth(symbols.line_start)
    + fn.strdisplaywidth(symbols.title_left)
    + 1
    + title_width
    + 1
    + fn.strdisplaywidth(symbols.title_right)
    + fn.strdisplaywidth(symbols.line_end)
  local pad_width = line_width - fixed_width
  if pad_width < 0 then
    pad_width = 0
  end

  local start_pad = 0
  local end_pad = pad_width
  if centered_text then
    start_pad = math.floor(pad_width / 2)
    end_pad = pad_width - start_pad
  elseif right_aligned_text then
    start_pad = pad_width
    end_pad = 0
  end

  -- Here `offset` already includes the mandatory space after the comment string
  -- (its width is comment_string + 1, e.g. 2 for `# `). line_width counts content
  -- only; centering / right-alignment positions content within doc_width after the
  -- prefix. The leading " " renders that mandatory prefix space.
  local lead_space = " "
  if centered_line then
    lead_space = " "
      .. rep(
        " ",
        math.floor((settings.doc_width - offset - base_line_width) / 2)
      )
  elseif right_aligned_line then
    lead_space = " " .. rep(" ", settings.doc_width - offset - base_line_width)
  end

  local is_block = false
  if lend ~= nil and lstart ~= nil then
    if math.abs(lend - lstart) > 0 then
      is_block = true
    else
      is_block = false
    end
  end

  local comment_style = settings.comment_style
  comment_style = normalize_comment_style(
    comment_style,
    comment_string_l,
    comment_string_b_start
  )

  local comment_string_int_row = get_row_comment_string(
    comment_style == "line" or (comment_style == "auto" and not is_block),
    comment_string_l,
    comment_string_b_start
  )

  local line = {}
  if settings.line_blank_line_above then
    table.insert(line, "")
  end
  if comment_style == "block" or (comment_style == "auto" and is_block) then
    table.insert(line, indent .. comment_string_b_start)
  end

  table.insert(
    line,
    string.format(
      "%s%s%s%s%s%s%s%s%s%s%s%s",
      indent,
      comment_string_int_row,
      lead_space,
      symbols.line_start,
      rep(symbols.line, start_pad),
      symbols.title_left,
      " ",
      text[1],
      " ",
      symbols.title_right,
      rep(symbols.line, end_pad),
      symbols.line_end
    )
  )
  if #text > 1 then
    for i, value in ipairs(text) do
      if i > 1 then
        table.insert(
          line,
          string.format("%s%s%s%s", indent, comment_string_int_row, " ", value)
        )
      end
    end
  end

  if comment_style == "block" or (comment_style == "auto" and is_block) then
    table.insert(line, indent .. comment_string_b_end)
  end

  if settings.line_blank_line_below then
    table.insert(line, "")
  end
  return line
end

---@param choice number
---@param lstart number
---@param lend number
local function display_box(choice, lstart, lend)
  local line_start_pos, line_end_pos = utils.get_range(lstart, lend)
  vim.api.nvim_buf_set_lines(
    0,
    line_start_pos - 1,
    line_end_pos,
    false,
    create_box(choice, lstart, lend)
  )
  -- Move the cursor to match the result
  vim.api.nvim_win_set_cursor(0, { set_cur_pos(line_end_pos), 1 })
end

---@param choice number
local function display_line(choice)
  local line = fn.line(".")
  line = tonumber(line) or 1

  vim.api.nvim_buf_set_lines(0, line - 1, line, false, create_line(choice))

  local cur = vim.api.nvim_win_get_cursor(0)
  if settings.line_blank_line_below then
    cur[1] = cur[1] + 1
  end
  if settings.line_blank_line_above then
    cur[1] = cur[1] + 1
  end
  vim.api.nvim_win_set_cursor(0, cur)
end

---@param choice number
---@param lstart number
---@param lend number
local function display_titled_line(choice, lstart, lend)
  local line_start_pos, line_end_pos = utils.get_range(lstart, lend)
  vim.api.nvim_buf_set_lines(
    0,
    line_start_pos - 1,
    line_end_pos,
    false,
    create_titled_line(choice, lstart, lend)
  )

  local cur = vim.api.nvim_win_get_cursor(0)
  if settings.line_blank_line_below then
    cur[1] = cur[1] + 1
  end
  if settings.line_blank_line_above then
    cur[1] = cur[1] + 1
  end
  vim.api.nvim_win_set_cursor(0, cur)
end

--         ╭──────────────────────────────────────────────────────────╮
--         │                     PUBLIC FUNCTIONS                     │
--         ╰──────────────────────────────────────────────────────────╯

local function set_text_alignment(alignment)
  centered_text = alignment == "center"
  right_aligned_text = alignment == "right"
end

local function set_box_alignment(alignment)
  centered_box = alignment == "center"
  right_aligned_box = alignment == "right"
end

local function set_line_alignment(alignment)
  centered_line = alignment == "center"
  right_aligned_line = alignment == "right"
end

local function box_command(box_alignment, text_alignment, is_adapted)
  return function(choice, lstart, lend)
    set_text_alignment(text_alignment)
    set_box_alignment(box_alignment)
    adapted = is_adapted
    display_box(choice, lstart, lend)
  end
end

local function line_command(line_alignment)
  return function(choice)
    set_line_alignment(line_alignment)
    display_line(choice)
  end
end

local function titled_line_command(line_alignment, text_alignment)
  return function(choice, lstart, lend)
    set_text_alignment(text_alignment)
    set_line_alignment(line_alignment)
    adapted = false
    display_titled_line(choice, lstart, lend)
  end
end

local print_labox = box_command("left", "left", true)
local print_cabox = box_command("center", "center", true)
local print_rabox = box_command("right", "right", true)

local function open_catalog()
  catalog.view_cat()
end

-- Config
---@param config? CommentBoxConfig
local function setup(config)
  settings = vim.tbl_deep_extend("force", settings, config or {})
end

-- ── Returns ───────────────────────────────────────────────────────────

return {
  llbox = box_command("left", "left", false),
  lcbox = box_command("left", "center", false),
  lrbox = box_command("left", "right", false),
  clbox = box_command("center", "left", false),
  ccbox = box_command("center", "center", false),
  crbox = box_command("center", "right", false),
  rlbox = box_command("right", "left", false),
  rcbox = box_command("right", "center", false),
  rrbox = box_command("right", "right", false),
  albox = print_labox, -- deprecated
  labox = print_labox,
  acbox = print_cabox, -- deprecated
  cabox = print_cabox,
  arbox = print_rabox, -- deprecated
  rabox = print_rabox,
  dbox = remove,
  yank = yank,
  line = line_command("left"),
  cline = line_command("center"),
  rline = line_command("right"),
  llline = titled_line_command("left", "left"),
  lcline = titled_line_command("left", "center"),
  lrline = titled_line_command("left", "right"),
  clline = titled_line_command("center", "left"),
  ccline = titled_line_command("center", "center"),
  crline = titled_line_command("center", "right"),
  rlline = titled_line_command("right", "left"),
  rcline = titled_line_command("right", "center"),
  rrline = titled_line_command("right", "right"),
  catalog = open_catalog,
  setup = setup,
}
