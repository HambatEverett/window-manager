# window-manager
This is my repository for my personal window manager for advanced peripherals 0.8's smart glasses overlay module.
<br>
# Installation
To add it to your program, run `wget https://github.com/HambatEverett/window-manager/raw/refs/heads/main/winlib.lua`, and put at the top of your program `require("winlib.lua")`.
<br>
# Methods
`update()`: Updates the screen, windows, and children to properly align them with origin windows.
<br>
<br>
`newWindow(x, y, w, h, name)`: Creates a new window with the specified coordinates, size, and name
<br>
<br>
`newChild(name, id, rx, ry, width, height, color, type, field, selectable)`: Creates a new child of the specified type.
<br>
`Field` has a different use depending on the child type (e.g. content of text, link of image), and `selectable` is for `inputHandler()` to be able to select the child.
<br>
Valid types: `text`, `texture`
<br>
<br>
`deleteWindow(window)`: Deletes the specified window. window is the index the window sits in of the `windows` table.
<br>
<br>
`deleteChild(window, child)`: [BROKEN DO NOT USE BROKEN DO NOT USE] Deletes the specified child. Child is the index the child sits in of the specified window's child table.
<br>
<br>
`inputHandler()`: A looping function that handles inputs. Requires a keyboard inside the smart glasses. allows you to select and interact with children and windows. When pressing a non selection key while having a child selected, OS event `child_pressed` will fire. it will carry `event, key, selectedWindow, selectedChild` with it.
