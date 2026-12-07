local M = {}

function M.first_leaf(node)
  if node[1] == "leaf" then
    return node[2]
  end

  return M.first_leaf(node[2][1])
end

-- Uses push/pop on a shared path table instead of vim.deepcopy per child,
-- reducing allocations from O(depth²) to O(depth).
function M.find_path(node, target_winid, path)
  path = path or {}

  if node[1] == "leaf" then
    if node[2] == target_winid then
      return path
    end
    return nil
  end

  for index, child in ipairs(node[2]) do
    table.insert(path, {
      kind = node[1],
      children = node[2],
      index = index,
    })

    local found = M.find_path(child, target_winid, path)
    if found then
      return found
    end

    table.remove(path) -- backtrack
  end

  return nil
end

function M.collect_tracks(path, target_winid, kind)
  local tracks = {
    {
      winid = target_winid,
      focused = true,
    },
  }

  for _, parent in ipairs(path) do
    if parent.kind == kind then
      for index, child in ipairs(parent.children) do
        if index ~= parent.index then
          table.insert(tracks, {
            winid = M.first_leaf(child),
            focused = false,
          })
        end
      end
    end
  end

  return tracks
end

return M
