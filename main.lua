smartglasses.modules.overlay.clear()
local WINDOW_LIMIT = true
local windows = {} -- {{window,x,y,w,h,nameobj,idobj,barObj,{{child,x,y,w,h,color,type,field, selectable},{...}}}}
local numbers = {1, 2, 3, 4, 5, 6, 7, 8, 9}
local selectedWin = 0
local selectedChild = 0

function update()
  for i, v in ipairs(windows) do
    local window = v[1]
    local winName = v[6]
    local winId = v[7]
    local winBar = v[8]
    window.setX(v[2])
    window.setY(v[3]) 
    window.setZ(0)
    window.setSizeX(v[4])
    window.setSizeY(v[5])

    winName.setX((v[2]-(v[4]/2)))
    winName.setY((v[3]-(v[5]/2)))
    winName.setZ(1)

    winBar.setX(v[2])
    winBar.setY((v[3]-((v[5]/2)-3)))
    winBar.setZ((i*100)+1)

    if selectedWin == i then
      winId.setX((v[2]+(v[4]/2)) - (6 * math.min(0.6, v[4] / 7)))
      winId.setY((v[3]-(v[5]/2)))
      winId.setZ((i*100)+3)
      winId.setColor(0xffd700)
    else
      winId.setX((v[2]+(v[4]/2)) - (6 * math.min(0.6, v[4] / 7)))
      winId.setY((v[3]-(v[5]/2)))
      winId.setZ((i*100)+3)
      winId.setColor(0xffffff)
    end
    for j, w in ipairs(v[9]) do
      if w[7] == "text" then
        if w[10] == true then
          if selectedChild == j then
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
  smartglasses.modules.overlay.update()
end

function newWindow(wx, wy, w, h, name)
  if #windows > 9 and WINDOW_LIMIT == true then
    error("Too many windows! Change WINDOW_LIMIT on line 2 to false to disable this")
  else
    local origin = smartglasses.modules.overlay.createRectangle({
      gui = true,
      x = wx,
      y = wy,
      sizeX = w,
      sizeY = h,
      opacity = 0.7,
      color = 0x808080
    })
    local barObj = smartglasses.modules.overlay.createRectangle({
      gui = true,
      x = wx,
      y = (wy-((h/2)-3)),
      sizeX = w,
      sizeY = 6,
      opacity = 0.7,
      color = 0x363737
    })
    local nameObj = smartglasses.modules.overlay.createText({
      gui = true,
      x = (wx-(w/2)),
      y = (wy-(h/2)),
      color = 0xffffff,
      content = name,
      shadow = true,
      fontSize = math.min(0.6, w / ((#name + 2) * 7))
    })
    local idObj = smartglasses.modules.overlay.createText({
      gui = true,
      x = (wx+(w/2))-7,
      y = (wy-(h/2)),
      color = 0xffffff,
      content = tostring(#windows+1),
      shadow = true,
      fontSize = math.min(0.6, w / 7)
    })
    table.insert(windows, {origin,wx,wy,w,h,nameObj,idObj,barObj,{}})
    update()
  end
end

function newChild(name, id, rx, ry, w, h, col, objType, field, selectable)
  if objType == "text" then
    if field == nil then
      error("Missing text field")
    end
    local childObj = smartglasses.modules.overlay.createText({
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
    update()
  elseif objType == "texture" then
    if field == nil then
      error("Missing image field")
    end
    local childObj = smartglasses.modules.overlay.createTexture({
      gui = true,
      x = (windows[id][2]-(windows[id][4]/2)) + rx,
      y = (windows[id][3]-(windows[id][5]/2)) + ry,
      sizeX = w,
      sizeY = h
    })
    print("boi")
    local imageURL = field
    local response = assert(http.get(imageURL, nil, true))
    childObj.load(response.readAll())
    update()
  else
    error("Invalid object type")
  end
end

function inputHandler()
  while true do
    local event, key, is_held = os.pullEvent("key")
    if key > 48 and key < 60 then
      selectedWin = key - 48
      selectedChild = 0
      update()
    elseif key == 48 then
      selectedWin = 0
      selectedChild = 0
      update()
    elseif key == 265 and selectedWin ~= 0 then
      selectedChild = math.max(0, selectedChild - 1)
      print(selectedChild)
      update()
    elseif key == 264 and selectedWin ~= 0 then
      selectedChild = math.min(#windows[selectedWin][9], selectedChild + 1)
      print(selectedChild)
      update()
    end
    -- 265 is up 264 is down
  end
end

--[[ as far as i know, fontsize 1 = 8x8 pixels(?).
    -Everett, Mon Dec 21 2026
]]

local thing = {"hey", "hi", "whats", "up","this","should","scale","it","more"}

newWindow(150,100,150,(#thing * 9),"test widow")
for i, v in ipairs(thing) do
  newChild("text",1,5,i*8,0.8,0,0x000000,"text",v, true)
end

inputHandler()
