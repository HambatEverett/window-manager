smartglasses.modules.overlay.clear()
local windows = {} -- {{window,x,y,w,h,name,{children}}}

function update()
  for i, v in ipairs(windows) do
    v[1].x = v[2]
    v[1].y = v[3]
    v[1].sizeX = v[4]
    v[1].sizeY = v[5]
    v[7][1].x = (v[2]-(v[4]/2))
    v[7][1].y = (v[3]-(v[5]/2))
    v[7][1].z = i2
  end
  smartglasses.modules.overlay.update()
  looper()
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
    z = 1
  })
  local idObj = smartglasses.modules.overlay.createText({
    gui = true,
    x = (wx+(w/2))-7,
    y = (wy-(h/2)),
    color = 0xffffff,
    content = tostring(#windows+1),
    shadow = true,
    z = 1
  })
  table.insert(windows, {origin,wx,wy,w,h,name,{nameObj,}})
end

function looper()
  os.startTimer(0.1)
  local event, id = os.pullEvent("timer")
  update()
end

newWindow(140,120,160,110,"my window")
update()
