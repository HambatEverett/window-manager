local winlib = {}
local overlay = smartglasses.modules.overlay

overlay.clear()
local WINDOW_LIMIT = true

windows = {} -- {{window,x,y,w,h,nameobj,idobj,barObj,name,{{child,x,y,w,h,color,type,field, name, selectable},{...}}}}
local selectedWin = 0
local selectedChild = 0
local selChiStart = 1

function winlib.update()
  for i, v in ipairs(windows) do
    local window = v[1]
    local winName = v[6]
    local winId = v[7]
    local winBar = v[8]
    window.setX(v[2])
    window.setY(v[3]) 
    window.setZ(i*100)
    window.setSizeX(v[4])
    window.setSizeY(v[5])

    winName.setX((v[2]-(v[4]/2)))
    winName.setY((v[3]-(v[5]/2)))
    winName.setZ(i*100+2)
    winName.setContent(v[9])

    winBar.setX(v[2])
    winBar.setY((v[3]-((v[5]/2)-3)))
    winBar.setZ((i*100)+1)
    winBar.setSizeX(v[4])

    if selectedWin == i then
      winId.setX((v[2]+(v[4]/2)) - (6 * math.min(0.6, v[4] / 7)))
      winId.setY((v[3]-(v[5]/2)))
      winId.setZ((i*100)+3)
      winId.setContent(tostring(i))
      winId.setColor(0xffd700)
    else
      winId.setX((v[2]+(v[4]/2)) - (6 * math.min(0.6, v[4] / 7)))
      winId.setY((v[3]-(v[5]/2)))
      winId.setZ((i*100)+3)
      winId.setContent(tostring(i))
      winId.setColor(0xffffff)
    end
    for j, w in ipairs(v[10]) do
      if w[7] == "text" then
        local obj = w[1]
        obj.setX((v[2]-(v[4]/2)) + w[2])
        obj.setY((v[3]-(v[5]/2)) + w[3])
        obj.setZ(((i*100)+3)+j)
        obj.setFontSize(w[4])
        if w[10] == true and selectedChild == j and selectedWin == i then
          obj.setColor(0xffd700)
        else
          obj.setColor(w[6])
        end
        obj.setContent(w[8])
        obj.setShadow(w[5])
      end
    end
  end
  overlay.update()
end

function winlib.newWindow(wx, wy, w, h, name)
  if #windows > 9 and WINDOW_LIMIT == true then
    error("Too many windows! Change WINDOW_LIMIT on line 2 to false to disable this")
  else
    local origin = overlay.createRectangle({
      gui = true,
      x = wx,
      y = wy,
      sizeX = w,
      sizeY = h,
      opacity = 0.7,
      color = 0x808080
    })
    local barObj = overlay.createRectangle({
      gui = true,
      x = wx,
      y = (wy-((h/2)-3)),
      sizeX = w,
      sizeY = 6,
      opacity = 0.7,
      color = 0x363737
    })
    local nameObj = overlay.createText({
      gui = true,
      x = (wx-(w/2)),
      y = (wy-(h/2)),
      color = 0xffffff,
      content = name,
      shadow = true,
      fontSize = math.min(0.6, w / ((#name + 2) * 7))
    })
    local idObj = overlay.createText({
      gui = true,
      x = (wx+(w/2))-7,
      y = (wy-(h/2)),
      color = 0xffffff,
      content = tostring(#windows+1),
      shadow = true,
      fontSize = math.min(0.6, w / 7)
    })
    table.insert(windows, {origin,wx,wy,w,h,nameObj,idObj,barObj,name,{}})
    winlib.update()
  end
end

function winlib.newChild(name, id, rx, ry, w, h, col, objType, field, selectable)
  if objType == "text" then
    local window
    if type(id) == "string" then
      for i, v in ipairs(windows) do
        if v[9] == id then
          window = v
        end
      end
    elseif type(id) == "number" then
      window = windows[id]
    end
    if field == nil then
      error("Missing text field")
    end

    local childObj = overlay.createText({
      gui = true,
      x = (window[2]-(window[4]/2)) + rx,
      y = (window[3]-(window[5]/2)) + ry,
      color = col,
      fontSize = w,
      content = tostring(field),
      shadow = h
    })

    table.insert(window[10], {childObj, rx, ry, w, h, col, objType, field, name, selectable})
    winlib.update()
  elseif objType == "texture" then
    local window
    if type(id) == "string" then
      for i, v in ipairs(windows) do
        if v[9] == id then
          window = v
        end
      end
    elseif type(id) == "number" then
      window = windows[id]
    end
    if field == nil then
      error("Missing image field")
    end

    local childObj = overlay.createTexture({
      gui = true,
      x = (window[2]-(window[4]/2)) + rx,
      y = (window[3]-(window[5]/2)) + ry,
      sizeX = w,
      sizeY = h
    })

    local imageURL = field
    local response = assert(http.get(imageURL, nil, true))
    childObj.load(response.readAll())

    table.insert(window[10], {childObj, rx, ry, w, h, col, objType, field, name, selectable})
    winlib.update()
  else
    error("Invalid object type")
  end
end

function winlib.deleteWindow(id, children, start)
  local window
  if start == nil then
    start = 1
  end
  if type(id) == "number" then
    window = windows[id]
  elseif type(id) == "string" then
    for i, v in ipairs(windows) do
      if v[9] == id then
        window = v
        id = i
        break
      end
    end
  end
  if children == false or children == nil then
    for i, v in ipairs(window[10]) do
      overlay.removeObject(v[1].getId())
    end
    overlay.removeObject(window[1].getId())
    overlay.removeObject(window[6].getId())
    overlay.removeObject(window[7].getId())
    overlay.removeObject(window[8].getId())
    table.remove(windows, id)
    selectedChild = 0
    selectedWin = 0
    winlib.update()
  elseif children == true then
    for i = #window[10], start, -1 do
      overlay.removeObject(window[10][i][1].getId())
      table.remove(window[10], i)
    end
    selectedChild = 0
    selectedWin = 0
    winlib.update()
  end
end

function winlib.deleteChild(wId, cId) -- evil fucked up function
  overlay.removeObject(windows[wId][10][cId][1].getId())
  table.remove(windows[wId][10], cId)
  selectedChild = 0
  winlib.update()
end

function winlib.modifyChild(wId, cId, rx, ry, w, h, col, field, selectable)
  local child
  local window

  if type(wId) == "number" then
    window = windows[wId]
  elseif type(wId) == "string" then
    for i, v in ipairs(windows) do
      if v[9] == wId then
        window = v
      end
    end
  end
  if type(cId) == "number" then
    child = window[10][cId]
  elseif type(cId) == "string" then
    for i, v in ipairs(window[10]) do
      if v[9] == cId then
        child = v
      end
    end
  end
    
  if rx ~= "_" then child[2] = rx end
  if ry ~= "_" then child[3] = ry end
  if w ~= "_" then child[4] = w end
  if h ~= "_" then child[5] = h end
  if col ~= "_" then child[6] = col end
  if field ~= "_" then child[8] = field end
  if selectable ~= "_" then child[10] = selectable end
  winlib.update()
end

function winlib.modifyWindow(wId, x, y, w, h, name)
  local window
  if type(wId) == "number" then
    window = windows[wId]
  elseif type(wId) == "string" then
    for i, v in ipairs(windows) do
      print("hiey")
      if v[9] == wId then
        print(v[9])
        window = v
      end
    end
  end
  if x ~= "_" then window[2] = x end
  if y ~= "_" then window[3] = y end
  if w ~= "_" then window[4] = w end
  if h ~= "_" then window[5] = h end
  if name ~= "_" then window[9] = name end
  winlib.update()
end

function winlib.getChildInfo(wId, cId, field)
  if field == "x" then
    return windows[wId][10][cId][2]
  elseif field == "y" then
    return windows[wId][10][cId][3]
  elseif field == "w" then
    return windows[wId][10][cId][4]
  elseif field == "h" then
    return windows[wId][10][cId][5]
  elseif field == "color" then
    return windows[wId][10][cId][6]
  elseif field == "type" then
    return windows[wId][10][cId][7]
  elseif field == "field" then
    return windows[wId][10][cId][8]
  elseif field == "name" then
    return windows[wId][10][cId][9]
  elseif field == "selectable" then
    return windows[wId][10][cId][10]
  end
end

function winlib.inputHandler()
  while true do
    local event, key, is_held = os.pullEvent("key")
    if key > 48 and key < 60 then -- numbers 1-9
      selectedWin = key - 48
      if windows[selectedWin] then
        for i, v in ipairs(windows[selectedWin][10]) do
          if winlib.getChildInfo(selectedWin, i, "selectable") == true then
            selChiStart = i
            break
          end
        end
      end
      selectedChild = selChiStart
      winlib.update()
    elseif key == 48 then -- 0
      selectedWin = 0
      selectedChild = 0
      winlib.update()
    elseif key == keys.up and selectedWin ~= 0 then
      selectedChild = math.max(selChiStart, selectedChild - 1)
      print(selectedChild)
      winlib.update()
    elseif key == keys.down and selectedWin ~= 0 then
      selectedChild = math.min(#windows[selectedWin][10], selectedChild + 1)
      print(selectedChild)
      winlib.update()
    elseif selectedChild ~= 0 and selectedWin ~= 0 then
        os.queueEvent("child_pressed", key, selectedWin, selectedChild)
    end
  end
end

--[[ as far as i know, fontsize 1 = 8x8 pixels(?).
    -Everett, Mon Dec 21 2026
]]

return winlib
