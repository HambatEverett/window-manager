smartglasses.modules.overlay.clear()
local windows = {} -- {{window,x,y,w,h,nameobj,idojb,{{child,x,y,h,w,color,type,field, selectable, selected},{...}}}}
local selectedWin = 0

function update()
  for i, v in ipairs(windows) do
    local window = v[1]
    local winName = v[6]
    local winId = v[7]
    window.setX(v[2])
    window.setY(v[3]) 
    window.setZ(i*100)
    window.setSizeX(v[4])
    window.setSizeY(v[5])

    winName.setX((v[2]-(v[4]/2)))
    winName.setY((v[3]-(v[5]/2)))
    winName.setZ((i*100)+1)
    if selectedWin == i then
      winId.setX((v[2]+(v[4]/2))-7 - (6 * math.min(0.6, v[4] / 7)))
      winId.setY((v[3]-(v[5]/2)))
      winId.setZ((i*100)+2)
      winId.setColor(0xffd700)
    else
      winId.setX((v[2]+(v[4]/2)) - (6 * math.min(0.6, v[4] / 7)))
      winId.setY((v[3]-(v[5]/2)))
      winId.setZ((i*100)+2)
      winId.setColor(0xffffff)
    end
    --[[
    for j, w in pairs(v[8]) do
      if w[7] == "text" then
        local obj = w[1]
        obj.setX(w[2])
      end
    end
    ]]
  end
  smartglasses.modules.overlay.update()
end

function newWindow(wx, wy, w, h, name)
  local origin = smartglasses.modules.overlay.createRectangle({
    gui = true,
    x = wx,
    y = wy,
    sizeX = w,
    sizeY = h,
    opacity = 0.7,
    color = 0x808080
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
  table.insert(windows, {origin,wx,wy,w,h,nameObj,idObj,{}})
  update()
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
      windows[id][8][name] = {childObj, rx, ry, w, h, col, objType, field, selectable, false}
    elseif not selectable then
      windows[id][8][name] = {childObj, rx, ry, w, h, col, objType, field, false, false}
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

--[[ as far as i know, fontsize 1 = 8x8 pixels(?).
    -Everett, Mon Dec 21 2026
]]

newWindow(150,100,150,150,"hippopotamonsosstripaquepadelliaphobia")
newChild("text",1,30,30,1,0,0x000000,"text","I finally got it working", true)
