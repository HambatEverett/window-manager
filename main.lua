-- 5 days and i finally finished it les go dude
local winlib = {}
local overlay = smartglasses.modules.overlay

overlay.clear()
local WINDOW_LIMIT = true

local windows = {} -- {{window,x,y,w,h,nameobj,idobj,barObj,{{child,x,y,w,h,color,type,field, selectable},{...}}}}
local numbers = {1, 2, 3, 4, 5, 6, 7, 8, 9}
local selectedWin = 0
local selectedChild = 0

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

    winBar.setX(v[2])
    winBar.setY((v[3]-((v[5]/2)-3)))
    winBar.setZ((i*100)+1)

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
    for j, w in ipairs(v[9]) do
      if w[7] == "text" then
        if w[10] == true then
          if selectedChild == j and selectedWin == i then
            print("it did")
            local obj = w[1]
            obj.setX((v[2]-(v[4]/2)) + w[2])
            obj.setY((v[3]-(v[5]/2)) + w[3])
            obj.setZ(((i*100)+3)+j)
            obj.setFontSize(w[4])
            obj.setColor(0xffd700)
            obj.setContent(w[8])
          else
            print("it didnt")
            local obj = w[1]
            obj.setX((v[2]-(v[4]/2)) + w[2])
            obj.setY((v[3]-(v[5]/2)) + w[3])
            obj.setZ(((i*100)+3)+j)
            obj.setFontSize(w[4])
            obj.setColor(w[6])
            obj.setContent(w[8])
          end
        end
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
    table.insert(windows, {origin,wx,wy,w,h,nameObj,idObj,barObj,{}})
    winlib.update()
  end
end

function winlib.newChild(name, id, rx, ry, w, h, col, objType, field, selectable)
  if objType == "text" then
    if field == nil then
      error("Missing text field")
    end

    local childObj = overlay.createText({
      gui = true,
      x = (windows[id][2]-(windows[id][4]/2)) + rx,
      y = (windows[id][3]-(windows[id][5]/2)) + ry,
      color = col,
      fontSize = w+h,
      content = tostring(field)
    })

    if selectable then
      table.insert(windows[id][9], {childObj, rx, ry, w, h, col, objType, field, name, selectable})
    elseif not selectable then
      table.insert(windows[id][9], {childObj, rx, ry, w, h, col, objType, field, name, false})
    end
    winlib.update()
  elseif objType == "texture" then
    if field == nil then
      error("Missing image field")
    end

    local childObj = overlay.createTexture({
      gui = true,
      x = (windows[id][2]-(windows[id][4]/2)) + rx,
      y = (windows[id][3]-(windows[id][5]/2)) + ry,
      sizeX = w,
      sizeY = h
    })

    local imageURL = field
    local response = assert(http.get(imageURL, nil, true))
    childObj.load(response.readAll())

    if selectable then
      table.insert(windows[id][9], {childObj, rx, ry, w, h, col, objType, field, name, selectable})
    elseif not selectable then
      table.insert(windows[id][9], {childObj, rx, ry, w, h, col, objType, field, name, false})
    end
    winlib.update()
  else
    error("Invalid object type")
  end
end

function winlib.deleteWindow(id)
  for i, v in ipairs(windows[id][9]) do
    overlay.removeObject(v[1].getId())
  end
  overlay.removeObject(windows[id][1].getId())
  overlay.removeObject(windows[id][6].getId())
  overlay.removeObject(windows[id][7].getId())
  overlay.removeObject(windows[id][8].getId())
  table.remove(windows, id)
  selectedChild = 0
  selectedWin = 0
  winlib.update()
end

function winlib.deleteChild(wId, cId) -- evil fucked up function
  overlay.removeObject(windows[wId][9][cId][1].getId())
  table.remove(windows[wId][9][cId], 1)
  selectedChild = 0
  winlib.update()
end

function winlib.inputHandler()
  while true do
    local event, key, is_held = os.pullEvent("key")
    if key > 48 and key < 60 then -- numbers 1-9
      selectedWin = key - 48
      selectedChild = 0
      winlib.update()
    elseif key == 48 then -- 0
      selectedWin = 0
      selectedChild = 0
      winlib.update()
    elseif key == keys.up and selectedWin ~= 0 then
      selectedChild = math.max(0, selectedChild - 1)
      print(selectedChild)
      winlib.update()
    elseif key == keys.down and selectedWin ~= 0 then
      selectedChild = math.min(#windows[selectedWin][9], selectedChild + 1)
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
