smartglasses.modules.overlay.clear()
local windows = {} -- {{window,x,y,w,h,nameobj,idojb,{{child,x,y,h,w,color,type,field},{...}}}}
local selectedWin = 0

function update()
  for i, v in ipairs(windows) do
    print(i)
    v[1].x = v[2]
    v[1].y = v[3]
    v[1].z = i
    v[1].sizeX = v[4]
    v[1].sizeY = v[5]

    v[6].x = (v[2]-(v[4]/2))
    v[6].y = (v[3]-(v[5]/2))
    v[6].z = i+1
    if selectedWin == i then
      v[7].x = (v[2]+(v[4]/2))-7
      v[7].y = (v[3]-(v[5]/2))
      v[7].z = i+1
      v[7].color = 0x000000
    else
      v[7].x = (v[2]+(v[4]/2))
      v[7].y = (v[3]-(v[5]/2))
      v[7].z = i+1
      v[7].color = 0xffffff
    end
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
    fontSize = h/120
  })
  local idObj = smartglasses.modules.overlay.createText({
    gui = true,
    x = (wx+(w/2))-7,
    y = (wy-(h/2)),
    color = 0xffffff,
    content = tostring(#windows+1),
    shadow = true,
    fontSize = h/120
  })
  table.insert(windows, {origin,wx,wy,w,h,nameObj,idObj,{}})
  update()
end

function newChild(name, id, rx, ry, w, h, col, objType, field)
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
    windows[id][8][name] = {childObj, rx, ry, w, h, col, objType, field}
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
--
newWindow(80,80,50,75,"Femme soul yams")
newChild("image",1,7,10,37,57,0x000000,"texture","https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcSsgVZN9Hegf-KScv8hf4caa0ShYQQfiYihJ2rIomaUrAOo1EYgLxidPik&s")
