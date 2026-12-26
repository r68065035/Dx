local Plrs=game:GetService("Players")
local UIS=game:GetService("UserInputService")
local RunSvc=game:GetService("RunService")
local TweenSvc=game:GetService("TweenService")
local HttpSvc=game:GetService("HttpService")
local Plr=Plrs.LocalPlayer
local GuiPar=(gethui and gethui())or Plr:WaitForChild("PlayerGui")
local Env=(getgenv and getgenv())or _G

local Lib={
 Version="2.0",
 Flags={},Options={},Toggles={},
 Unloaded=false,
 _ThemeObjects={},_Gradients={},_DependencyBoxes={},_Keybinds={},_WindowConns={},_UnloadFuncs={},
 _SaveIgnore={},_IgnoreTheme=false,
}
Env.Options=Lib.Options
Env.Toggles=Lib.Toggles

local function RGB(R,G,B)return Color3.fromRGB(R,G,B)end
Lib.Themes={
 ["Cheap Green"]={Accent=RGB(0,255,90),Background=RGB(0,0,0),Frame=RGB(3,3,3),Element=RGB(8,8,8),Text=RGB(0,0,0),TextOutline=RGB(255,255,255),Stroke=RGB(255,255,255)},
 ["Silver Gold"]={Accent=RGB(255,190,40),Background=RGB(0,0,0),Frame=RGB(5,5,5),Element=RGB(12,12,12),Text=RGB(0,0,0),TextOutline=RGB(255,255,255),Stroke=RGB(230,230,230)},
 Midnight={Accent=RGB(0,170,255),Background=RGB(2,5,12),Frame=RGB(5,10,22),Element=RGB(10,18,34),Text=RGB(0,0,0),TextOutline=RGB(255,255,255),Stroke=RGB(180,220,255)},
 ["Purple Haze"]={Accent=RGB(180,80,255),Background=RGB(8,2,14),Frame=RGB(14,6,24),Element=RGB(22,10,36),Text=RGB(0,0,0),TextOutline=RGB(255,255,255),Stroke=RGB(230,200,255)},
 Crimson={Accent=RGB(255,45,65),Background=RGB(12,0,2),Frame=RGB(20,4,6),Element=RGB(30,8,10),Text=RGB(0,0,0),TextOutline=RGB(255,255,255),Stroke=RGB(255,210,215)},
 Ocean={Accent=RGB(0,230,210),Background=RGB(0,10,12),Frame=RGB(3,18,20),Element=RGB(6,28,30),Text=RGB(0,0,0),TextOutline=RGB(255,255,255),Stroke=RGB(200,255,250)},
 Light={Accent=RGB(0,200,80),Background=RGB(245,245,245),Frame=RGB(255,255,255),Element=RGB(232,232,232),Text=RGB(255,255,255),TextOutline=RGB(0,0,0),Stroke=RGB(0,0,0)},
}
Lib.Theme={}
for K,V in pairs(Lib.Themes["Cheap Green"])do Lib.Theme[K]=V end
Lib.CurrentTheme="Cheap Green"

local function Mk(Cls,Props,Par)
 local Obj=Instance.new(Cls)
 for K,V in pairs(Props)do Obj[K]=V end
 Obj.Parent=Par
 return Obj
end
local function Corn(Obj,Rad)
 return Mk("UICorner",{CornerRadius=UDim.new(0,Rad or 8)},Obj)
end
local function Conn(Signal,Fn)
 local C=Signal:Connect(Fn)
 table.insert(Lib._WindowConns,C)
 return C
end
local function ThemeReg(Obj,Role,Prop)
 table.insert(Lib._ThemeObjects,{Obj=Obj,Role=Role,Prop=Prop})
 if Lib.Theme[Role]then Obj[Prop]=Lib.Theme[Role]end
 return Obj
end
local function FrameTheme(Obj,Role)
 ThemeReg(Obj,Role or"Element","BackgroundColor3")
 return Obj
end
local function TextTheme(Obj)
 ThemeReg(Obj,"Text","TextColor3")
 ThemeReg(Obj,"TextOutline","TextStrokeColor3")
 Obj.TextStrokeTransparency=0
 return Obj
end
local function WhiteStroke(Obj,Thick,Trans)
 local S=Mk("UIStroke",{Thickness=Thick or 1,Transparency=Trans or 0,ApplyStrokeMode=Enum.ApplyStrokeMode.Border},Obj)
 ThemeReg(S,"Stroke","Color")
 return S
end
local function GradientSeq()
 return ColorSequence.new({
  ColorSequenceKeypoint.new(0,Lib.Theme.Accent),
  ColorSequenceKeypoint.new(.5,RGB(0,0,0)),
  ColorSequenceKeypoint.new(1,Lib.Theme.Accent)
 })
end
local function GradientStroke(Obj,Thick)
 local S=Mk("UIStroke",{Color=RGB(255,255,255),Thickness=Thick or 2,Transparency=0,ApplyStrokeMode=Enum.ApplyStrokeMode.Border},Obj)
 local G=Mk("UIGradient",{Color=GradientSeq(),Rotation=0},S)
 table.insert(Lib._Gradients,G)
 return S,G
end
local function Lbl(Par,Txt,Size,Pos,TxtSize,Bold,Align)
 local L=Mk("TextLabel",{Size=Size,Position=Pos,BackgroundTransparency=1,Text=Txt or"",Font=Bold==false and Enum.Font.Gotham or Enum.Font.GothamBold,TextSize=TxtSize or 14,TextXAlignment=Align or Enum.TextXAlignment.Left,TextTruncate=Enum.TextTruncate.AtEnd},Par)
 TextTheme(L)
 return L
end
local function BtnStyle(Btn,Txt,TxtSize)
 Btn.Text=Txt or""
 Btn.Font=Enum.Font.GothamBold
 Btn.TextSize=TxtSize or 14
 Btn.AutoButtonColor=false
 Btn.BorderSizePixel=0
 Btn.ClipsDescendants=true
 TextTheme(Btn)
 return Btn
end
local function ColorHex(C)
 return string.format("#%02X%02X%02X",math.floor(C.R*255+.5),math.floor(C.G*255+.5),math.floor(C.B*255+.5))
end
local function HexColor(Hex)
 if typeof(Hex)=="Color3"then return Hex end
 Hex=tostring(Hex or""):gsub("#","")
 if #Hex~=6 then return nil end
 local Ok,C=pcall(function()return Color3.fromHex(Hex)end)
 return Ok and C or nil
end
function Lib:ApplyTheme(Theme,KeepName)
 local Data=Theme
 if type(Theme)=="string"then
  Data=Lib.Themes[Theme]
  if not Data then return false end
  Lib.CurrentTheme=Theme
 elseif not KeepName then
  Lib.CurrentTheme="Custom"
 end
 for K,V in pairs(Data)do
  if typeof(V)=="Color3"then Lib.Theme[K]=V end
 end
 for _,Item in ipairs(Lib._ThemeObjects)do
  if Item.Obj.Parent and Lib.Theme[Item.Role]then
   Item.Obj[Item.Prop]=Lib.Theme[Item.Role]
  end
 end
 for _,G in ipairs(Lib._Gradients)do
  if G.Parent then G.Color=GradientSeq()end
 end
 if Lib.ThemeManager and Lib.ThemeManager._SyncPickers then
  Lib.ThemeManager._SyncPickers()
 end
 return true
end
Lib.SetTheme=Lib.ApplyTheme

local IconTable=nil
pcall(function()
 local Icons=loadstring(game:HttpGet("https://raw.githubusercontent.com/Footagesus/Icons/refs/heads/main/lucide/dist/Icons.lua"))()
 if type(Icons)=="table"then IconTable=Icons end
end)
local IconAlias={home="house",main="house",combat="swords",visual="eye",visuals="eye",world="globe",utility="shield",players="users",loader="code",movement="move",config="settings",theme="palette"}
local function GetIcon(Name)
 if not Name then return nil end
 Name=tostring(Name):lower():gsub("%s+","-")
 Name=IconAlias[Name]or Name
 if not IconTable then return nil end
 local V=IconTable[Name]
 if V==nil then
  local Pascal=Name:gsub("(%a)([%w]*)",function(A,B)return A:upper()..B end):gsub("-","")
  V=IconTable[Pascal]
 end
 if type(V)=="table"then V=V.Image or V.Id or V.AssetId or V[1]end
 if type(V)=="number"then return"rbxassetid://"..V end
 if type(V)=="string"then
  if V:match("^%d+$")then return"rbxassetid://"..V end
  return V
 end
 return nil
end

local function UpdateDependencyBoxes()
 for _,Dep in ipairs(Lib._DependencyBoxes)do
  local Show=true
  if Dep._ParentDep and not Dep._ParentDep._DepVisible then Show=false end
  if Show and Dep._Dependencies then
   for _,Rule in ipairs(Dep._Dependencies)do
    local Element=Rule[1]or Rule.Element
    local Expected=Rule[2]
    if Expected==nil then Expected=Rule.Value end
    if Element then
     local Val=Element.Value
     if Element.Type=="KeyPicker"and Element.GetState then Val=Element:GetState()end
     if type(Expected)=="function"then
      if not Expected(Val,Element)then Show=false end
     elseif Val~=Expected then
      Show=false
     end
    end
   end
  end
  Dep._DepVisible=Show
  if Dep._Outer then Dep._Outer.Visible=Show end
 end
 if Lib._UpdateWindowHeight then Lib._UpdateWindowHeight()end
end
Lib.UpdateDependencyBoxes=UpdateDependencyBoxes

local function RegisterElement(Obj)
 if Obj.Index then
  Lib.Options[Obj.Index]=Obj
  if Obj.Type=="Toggle"then Lib.Toggles[Obj.Index]=Obj end
  Lib.Flags[Obj.Index]=Obj.Value
 end
 Env.Options=Lib.Options
 Env.Toggles=Lib.Toggles
end
local function NewElement(Type,Index,Opts,Row)
 local Obj={Type=Type,Index=Index,Flag=Index,Options=Opts,Row=Row,Value=Opts.Default,_OnChanged={},_Callback=Opts.Callback}
 function Obj:OnChanged(Fn)
  table.insert(Obj._OnChanged,Fn)
  return Obj
 end
 function Obj:Get()return Obj.Value end
 function Obj:Set(...)
  if Obj._Set then Obj._Set(...)end
  return Obj
 end
 function Obj:SetValue(...)
  if Obj._Set then Obj._Set(...)end
  return Obj
 end
 function Obj:SetVisibility(Visible)
  if Obj.Row then Obj.Row.Visible=Visible end
  UpdateDependencyBoxes()
  return Obj
 end
 function Obj:_Fire(...)
  if Obj.Index then Lib.Flags[Obj.Index]=Obj.Value end
  if Obj._Callback then pcall(Obj._Callback,...)end
  for _,Fn in ipairs(Obj._OnChanged)do pcall(Fn,...)end
  UpdateDependencyBoxes()
 end
 RegisterElement(Obj)
 return Obj
end
local function Normalize(Index,Opts)
 if type(Index)=="table"then
  Opts=Index
  Index=Opts.Flag or Opts.Index
 elseif type(Index)=="string"and type(Opts)=="table"then
  Opts.Flag=Opts.Flag or Index
 elseif type(Index)=="string"and Opts==nil then
  Opts={Text=Index}
  Index=nil
 end
 Opts=Opts or{}
 Opts.Name=Opts.Name or Opts.Text or Index or"Element"
 Opts.Text=Opts.Text or Opts.Name
 return Index,Opts
end

local MakeElements
local CreateColorPickerObject
local CreateKeyPickerObject
local AttachPickers

local function UpdateKeybindFrame()
 if not Lib.KeybindFrame then return end
 local Lines={}
 for _,Bind in ipairs(Lib._Keybinds)do
  if not Bind.Options.NoUI then
   table.insert(Lines,(Bind.Options.Text or Bind.Index or"Keybind").." ["..tostring(Bind.Value).."] "..Bind.Mode..(Bind:GetState()and" ON"or""))
  end
 end
 local LblObj=Lib.KeybindFrame:FindFirstChild("List")
 if LblObj then LblObj.Text=table.concat(Lines,"\n")end
 Lib.KeybindFrame.Size=UDim2.new(0,220,0,math.max(34,20+#Lines*18))
end

CreateKeyPickerObject=function(Index,Opts,ParentToggle)
 Index,Opts=Normalize(Index,Opts)
 Opts.Default=Opts.Default or"None"
 Opts.Mode=Opts.Mode or"Toggle"
 local Obj=NewElement("KeyPicker",Index,Opts,nil)
 Obj.Value=tostring(Opts.Default)
 Obj.Mode=Opts.Mode
 Obj._State=false
 Obj._Buttons={}
 Obj._ModeButtons={}
 Obj._ClickFuncs={}
 Obj._ChangedFuncs={}
 Obj._ParentToggle=ParentToggle
 local function RefreshButtons()
  for _,B in ipairs(Obj._Buttons)do
   if B.Parent then B.Text=Lib._ListeningKeybind==Obj and"..."or tostring(Obj.Value)end
  end
  for _,B in ipairs(Obj._ModeButtons)do
   if B.Parent then B.Text=Obj.Mode end
  end
  UpdateKeybindFrame()
 end
 Obj._RefreshButtons=RefreshButtons
 function Obj:GetState()
  if Obj.Mode=="Always"then return true end
  if Obj.Mode=="Hold"then
   if Obj.Value=="MB1"then return UIS:IsMouseButtonPressed(Enum.UserInputType.MouseButton1)end
   if Obj.Value=="MB2"then return UIS:IsMouseButtonPressed(Enum.UserInputType.MouseButton2)end
   if Obj.Value=="MB3"then return UIS:IsMouseButtonPressed(Enum.UserInputType.MouseButton3)end
   local Ok,Key=pcall(function()return Enum.KeyCode[Obj.Value]end)
   return Ok and Key and UIS:IsKeyDown(Key)or false
  end
  return Obj._State
 end
 function Obj:OnClick(Fn)
  table.insert(Obj._ClickFuncs,Fn)
  return Obj
 end
 function Obj:OnChanged(Fn)
  table.insert(Obj._ChangedFuncs,Fn)
  return Obj
 end
 local function FireChanged()
  if Obj.Index then Lib.Flags[Obj.Index]=Obj.Value end
  if Opts.ChangedCallback then pcall(Opts.ChangedCallback,Obj.Value)end
  for _,Fn in ipairs(Obj._ChangedFuncs)do pcall(Fn,Obj.Value)end
  RefreshButtons()
  UpdateDependencyBoxes()
 end
 Obj._FireChanged=FireChanged
 Obj._Set=function(Value,Mode)
  if type(Value)=="table"then
   Mode=Value[2]or Value.Mode
   Value=Value[1]or Value.Key or Value.Value
  end
  if Value~=nil then Obj.Value=tostring(Value)end
  if Mode then Obj.Mode=Mode end
  FireChanged()
 end
 function Obj:SetMode(Mode)
  Obj.Mode=Mode
  FireChanged()
 end
 function Obj:_Press(Pressed)
  local State
  if Obj.Mode=="Toggle"then
   if not Pressed then return end
   Obj._State=not Obj._State
   State=Obj._State
   for _,Fn in ipairs(Obj._ClickFuncs)do pcall(Fn,State)end
  elseif Obj.Mode=="Hold"then
   Obj._State=Pressed
   State=Pressed
  else
   if not Pressed then return end
   State=true
  end
  if Opts.SyncToggleState and Obj._ParentToggle and Obj._ParentToggle.SetValue then
   Obj._ParentToggle:SetValue(State)
  end
  if Obj._Callback then pcall(Obj._Callback,State)end
  UpdateKeybindFrame()
  UpdateDependencyBoxes()
 end
 table.insert(Lib._Keybinds,Obj)
 RegisterElement(Obj)
 RefreshButtons()
 return Obj
end

local function MakeKeyButton(Parent,Obj,Size,Pos)
 local B=Mk("TextButton",{Size=Size,Position=Pos,BorderSizePixel=0},Parent)
 BtnStyle(B,tostring(Obj.Value),12)
 Corn(B,8)
 FrameTheme(B,"Element")
 WhiteStroke(B,1,0)
 table.insert(Obj._Buttons,B)
 B.MouseButton1Click:Connect(function()
  Lib._ListeningKeybind=Obj
  Obj._RefreshButtons()
 end)
 B.MouseButton2Click:Connect(function()
  local Modes={Always="Toggle",Toggle="Hold",Hold="Always"}
  Obj:SetMode(Modes[Obj.Mode]or"Toggle")
 end)
 return B
end
local function MakeModeButton(Parent,Obj,Size,Pos)
 local B=Mk("TextButton",{Size=Size,Position=Pos,BorderSizePixel=0},Parent)
 BtnStyle(B,Obj.Mode,11)
 Corn(B,8)
 FrameTheme(B,"Element")
 WhiteStroke(B,1,0)
 table.insert(Obj._ModeButtons,B)
 B.MouseButton1Click:Connect(function()
  local Modes={Always="Toggle",Toggle="Hold",Hold="Always"}
  Obj:SetMode(Modes[Obj.Mode]or"Toggle")
 end)
 return B
end

CreateColorPickerObject=function(Index,Opts)
 Index,Opts=Normalize(Index,Opts)
 local Obj=NewElement("ColorPicker",Index,Opts,nil)
 Obj.Value=typeof(Opts.Default)=="Color3"and Opts.Default or RGB(0,255,90)
 Obj.Transparency=Opts.Transparency
 Obj._Buttons={}
 Obj._HexLabels={}
 local H,S,V=Obj.Value:ToHSV()
 Obj._H,Obj._S,Obj._V=H,S,V
 local function Refresh()
  for _,B in ipairs(Obj._Buttons)do
   if B.Parent then
    B.BackgroundColor3=Obj.Value
    B.BackgroundTransparency=Obj.Transparency or 0
   end
  end
  for _,L in ipairs(Obj._HexLabels)do
   if L.Parent then L.Text=ColorHex(Obj.Value)end
  end
  if Lib._ColorPopupPicker==Obj and Lib._RefreshColorPopup then
   Lib._RefreshColorPopup()
  end
 end
 Obj._RefreshButtons=Refresh
 Obj._Set=function(Color,Transparency)
  if type(Color)=="table"then
   Transparency=Color[2]or Color.Transparency
   Color=Color[1]or Color.Value or Color.Color
  end
  if typeof(Color)=="string"then Color=HexColor(Color)end
  if typeof(Color)=="Color3"then
   Obj.Value=Color
   Obj._H,Obj._S,Obj._V=Color:ToHSV()
  end
  if Transparency~=nil then Obj.Transparency=Transparency end
  Refresh()
  Obj:_Fire(Obj.Value,Obj.Transparency)
 end
 function Obj:SetValueRGB(Color,Transparency)
  Obj._Set(Color,Transparency)
  return Obj
 end
 function Obj:_SetHSV(NewH,NewS,NewV,Transparency)
  Obj._H=math.clamp(NewH,0,1)
  Obj._S=math.clamp(NewS,0,1)
  Obj._V=math.clamp(NewV,0,1)
  Obj.Value=Color3.fromHSV(Obj._H,Obj._S,Obj._V)
  if Transparency~=nil then Obj.Transparency=math.clamp(Transparency,0,1)end
  Refresh()
  Obj:_Fire(Obj.Value,Obj.Transparency)
 end
 RegisterElement(Obj)
 Refresh()
 return Obj
end
local function MakeColorButton(Parent,Obj,Size,Pos)
 local B=Mk("TextButton",{Size=Size,Position=Pos,Text="",AutoButtonColor=false,BorderSizePixel=0,ClipsDescendants=true,BackgroundColor3=Obj.Value,BackgroundTransparency=Obj.Transparency or 0},Parent)
 Corn(B,8)
 WhiteStroke(B,1,0)
 table.insert(Obj._Buttons,B)
 B.MouseButton1Click:Connect(function()
  if Lib._OpenColorPopup then Lib._OpenColorPopup(Obj)end
 end)
 return B
end

AttachPickers=function(Obj,Row,RightReserve,LabelObj)
 Obj._AddonCount=0
 local function NextPos(Width)
  Obj._AddonCount+=1
  local X=-(RightReserve+(Obj._AddonCount-1)*40+Width)
  if LabelObj then
   LabelObj.Size=UDim2.new(1,-(RightReserve+Obj._AddonCount*40+16),1,0)
  end
  return UDim2.new(1,X,.5,-13)
 end
 function Obj:AddColorPicker(Index,Opts)
  local Picker=CreateColorPickerObject(Index,Opts)
  MakeColorButton(Row,Picker,UDim2.new(0,34,0,26),NextPos(34))
  return Picker
 end
 function Obj:AddKeyPicker(Index,Opts)
  local Picker=CreateKeyPickerObject(Index,Opts,Obj.Type=="Toggle"and Obj or nil)
  MakeKeyButton(Row,Picker,UDim2.new(0,34,0,26),NextPos(34))
  return Picker
 end
 Obj.AddColorpicker=Obj.AddColorPicker
 Obj.AddKeybind=Obj.AddKeyPicker
 Obj.CreateColorpicker=Obj.AddColorPicker
 Obj.CreateKeybind=Obj.AddKeyPicker
end

MakeElements=function(ParentFrame,Refresh,DepParent)
 local C={_Parent=ParentFrame,_Order=0,_Refresh=Refresh,_DepParent=DepParent}
 local function NextOrd()
  C._Order+=1
  return C._Order
 end
 C._NextOrd=NextOrd
 local function Outer(H,Transparent)
  local R=Mk("Frame",{Size=UDim2.new(1,-4,0,H or 42),BorderSizePixel=0,LayoutOrder=NextOrd(),ClipsDescendants=false,BackgroundTransparency=Transparent and 1 or 0},ParentFrame)
  if not Transparent then
   Corn(R,10)
   FrameTheme(R,"Element")
   WhiteStroke(R,1,0)
  end
  if Refresh then Refresh()end
  return R
 end
 C._Outer=Outer
 local function ContainerObject(OuterFrame,HeaderH,IsGroup)
  local Inner=Mk("Frame",{Size=UDim2.new(1,-8,0,0),Position=UDim2.new(0,4,0,HeaderH),BackgroundTransparency=1,BorderSizePixel=0,ClipsDescendants=false},OuterFrame)
  local Layout=Mk("UIListLayout",{Padding=UDim.new(0,8),SortOrder=Enum.SortOrder.LayoutOrder,HorizontalAlignment=Enum.HorizontalAlignment.Center},Inner)
  local Obj={}
  local function UpdateHeight()
   local Content=Layout.AbsoluteContentSize.Y
   Inner.Size=UDim2.new(1,-8,0,Content)
   OuterFrame.Size=UDim2.new(1,-4,0,HeaderH+(Content>0 and Content+8 or 0))
   if Refresh then Refresh()end
   if Lib._UpdateWindowHeight then Lib._UpdateWindowHeight()end
  end
  Layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(UpdateHeight)
  local Elements=MakeElements(Inner,UpdateHeight,DepParent)
  for K,V in pairs(Elements)do Obj[K]=V end
  Obj._Outer=OuterFrame
  Obj._Inner=Inner
  Obj._Layout=Layout
  Obj._UpdateHeight=UpdateHeight
  if IsGroup then Obj._IsGroupbox=true end
  UpdateHeight()
  return Obj
 end

 function C:CreateSection(Txt)
  local R=Outer(26)
  Lbl(R,Txt,UDim2.new(1,-24,0,26),UDim2.new(0,12,0,0),13)
  local Obj=ContainerObject(R,26,true)
  Obj._IsSection=true
  return Obj
 end
 function C:AddSection(Txt)return C:CreateSection(Txt)end
 function C:CreateGroupbox(Name)
  local R=Outer(34)
  Lbl(R,Name or"Groupbox",UDim2.new(1,-24,0,34),UDim2.new(0,12,0,0),14)
  return ContainerObject(R,34,true)
 end
 C.AddGroupbox=C.CreateGroupbox
 C.AddLeftGroupbox=C.CreateGroupbox
 C.AddRightGroupbox=C.CreateGroupbox
 C.CreateLeftGroupbox=C.CreateGroupbox
 C.CreateRightGroupbox=C.CreateGroupbox

 function C:CreateDependencyBox()
  local R=Outer(0,true)
  local Obj=ContainerObject(R,0,false)
  Obj._IsDependencyBox=true
  Obj._ParentDep=DepParent
  Obj._DepVisible=true
  Obj._Dependencies={}
  function Obj:SetupDependencies(Deps)
   Obj._Dependencies=Deps or{}
   UpdateDependencyBoxes()
   return Obj
  end
  local OldMake=Obj.CreateDependencyBox
  Obj.CreateDependencyBox=function(Self)
   local SubOuter=Self._Outer
   local SubElements=MakeElements(Self._Inner,Self._UpdateHeight,Obj)
   return SubElements:CreateDependencyBox()
  end
  Obj.AddDependencyBox=Obj.CreateDependencyBox
  table.insert(Lib._DependencyBoxes,Obj)
  return Obj
 end
 C.AddDependencyBox=C.CreateDependencyBox

 function C:CreateTabbox()
  local R=Outer(36)
  local Header=Mk("ScrollingFrame",{Size=UDim2.new(1,-8,0,30),Position=UDim2.new(0,4,0,3),BackgroundTransparency=1,BorderSizePixel=0,ScrollBarThickness=0,CanvasSize=UDim2.new(0,0,0,0),ScrollingDirection=Enum.ScrollingDirection.X,ScrollingEnabled=false,ClipsDescendants=true},R)
  Mk("UIPadding",{PaddingLeft=UDim.new(0,2),PaddingRight=UDim.new(0,10)},Header)
  local HeaderLayout=Mk("UIListLayout",{Padding=UDim.new(0,6),SortOrder=Enum.SortOrder.LayoutOrder,FillDirection=Enum.FillDirection.Horizontal,HorizontalAlignment=Enum.HorizontalAlignment.Left},Header)
  local function HeaderScale()
   return math.max(Header.AbsoluteSize.Y/30,.1)
  end
  local function HeaderMaxScroll()
   return math.max(HeaderLayout.AbsoluteContentSize.X+16-Header.AbsoluteSize.X/HeaderScale(),0)
  end
  HeaderLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
   Header.CanvasSize=UDim2.new(0,HeaderLayout.AbsoluteContentSize.X+16,0,0)
   Header.CanvasPosition=Vector2.new(math.clamp(Header.CanvasPosition.X,0,HeaderMaxScroll()),0)
  end)
  local HeaderDragStart,HeaderCanvasStart,HeaderDragMoved=nil,0,false
  local function InsideHeader(Pos)
   local AP,AS=Header.AbsolutePosition,Header.AbsoluteSize
   return Pos.X>=AP.X and Pos.X<=AP.X+AS.X and Pos.Y>=AP.Y and Pos.Y<=AP.Y+AS.Y
  end
  Conn(UIS.InputBegan,function(Inp)
   if(Inp.UserInputType==Enum.UserInputType.MouseButton1 or Inp.UserInputType==Enum.UserInputType.Touch)and InsideHeader(Inp.Position)then
    HeaderDragStart=Inp.Position
    HeaderCanvasStart=Header.CanvasPosition.X
   end
  end)
  Conn(UIS.InputChanged,function(Inp)
   if HeaderDragStart and(Inp.UserInputType==Enum.UserInputType.MouseMovement or Inp.UserInputType==Enum.UserInputType.Touch)then
    local DeltaX=(Inp.Position.X-HeaderDragStart.X)/HeaderScale()
    if math.abs(DeltaX)>6 then HeaderDragMoved=true end
    Header.CanvasPosition=Vector2.new(math.clamp(HeaderCanvasStart-DeltaX,0,HeaderMaxScroll()),0)
   end
  end)
  Conn(UIS.InputEnded,function(Inp)
   if HeaderDragStart and(Inp.UserInputType==Enum.UserInputType.MouseButton1 or Inp.UserInputType==Enum.UserInputType.Touch)then
    HeaderDragStart=nil
    if HeaderDragMoved then
     task.delay(.12,function()HeaderDragMoved=false end)
    end
   end
  end)
  local Pages=Mk("Frame",{Size=UDim2.new(1,-8,0,0),Position=UDim2.new(0,4,0,36),BackgroundTransparency=1,BorderSizePixel=0,ClipsDescendants=false},R)
  local Tabbox={_Outer=R,_Tabs={},_Active=nil}
  local function UpdateHeight()
   local Content=0
   if Tabbox._Active then Content=Tabbox._Active._Layout.AbsoluteContentSize.Y end
   Pages.Size=UDim2.new(1,-8,0,Content)
   R.Size=UDim2.new(1,-4,0,36+(Content>0 and Content+8 or 0))
   if Refresh then Refresh()end
   if Lib._UpdateWindowHeight then Lib._UpdateWindowHeight()end
  end
  Tabbox._UpdateHeight=UpdateHeight
  function Tabbox:AddTab(Name)
   local Btn=Mk("TextButton",{Size=UDim2.new(0,math.max(64,#tostring(Name)*8+22),0,30),BorderSizePixel=0,LayoutOrder=#Tabbox._Tabs+1},Header)
   BtnStyle(Btn,Name,13)
   Corn(Btn,8)
   FrameTheme(Btn,"Frame")
   WhiteStroke(Btn,1,0)
   local Page=Mk("Frame",{Size=UDim2.new(1,0,0,0),BackgroundTransparency=1,BorderSizePixel=0,Visible=false,ClipsDescendants=false},Pages)
   local Layout=Mk("UIListLayout",{Padding=UDim.new(0,8),SortOrder=Enum.SortOrder.LayoutOrder,HorizontalAlignment=Enum.HorizontalAlignment.Center},Page)
   local TabObj={}
   local function PageHeight()
    local Content=Layout.AbsoluteContentSize.Y
    Page.Size=UDim2.new(1,0,0,Content)
    if Tabbox._Active==TabObj then UpdateHeight()end
   end
   Layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(PageHeight)
   local Elements=MakeElements(Page,PageHeight,DepParent)
   for K,V in pairs(Elements)do TabObj[K]=V end
   TabObj._Outer=Page
   TabObj._Inner=Page
   TabObj._Layout=Layout
   TabObj._UpdateHeight=PageHeight
   TabObj._Btn=Btn
   TabObj.Name=Name
   local function Select()
    for _,T in ipairs(Tabbox._Tabs)do
     T._Outer.Visible=false
     FrameTheme(T._Btn,"Frame")
    end
    Page.Visible=true
    Tabbox._Active=TabObj
    ThemeReg(Btn,"Accent","BackgroundColor3")
    UpdateHeight()
   end
   TabObj.Select=Select
   Btn.MouseButton1Click:Connect(function()
    if HeaderDragMoved then return end
    Select()
   end)
   table.insert(Tabbox._Tabs,TabObj)
   if #Tabbox._Tabs==1 then Select()end
   return TabObj
  end
  Tabbox.CreateTab=Tabbox.AddTab
  function Tabbox:SelectTab(Name)
   for _,T in ipairs(Tabbox._Tabs)do
    if T.Name==Name then T.Select()end
   end
  end
  return Tabbox
 end
 C.AddTabbox=C.CreateTabbox
 C.AddLeftTabbox=C.CreateTabbox
 C.AddRightTabbox=C.CreateTabbox
 C.CreateLeftTabbox=C.CreateTabbox
 C.CreateRightTabbox=C.CreateTabbox

 function C:CreateLabel(Index,Opts)
  local Name
  if type(Index)=="string"and type(Opts)~="table"then
   Name=Index
   Index=nil
   Opts={}
  else
   Index,Opts=Normalize(Index,Opts)
   Name=Opts.Name
  end
  local R=Outer(36)
  local TextLbl=Lbl(R,Name,UDim2.new(1,-24,1,0),UDim2.new(0,12,0,0),14)
  if Opts.Wrap then
   TextLbl.TextWrapped=true
   TextLbl.TextTruncate=Enum.TextTruncate.None
  end
  local Obj=NewElement("Label",Index,Opts,R)
  Obj.Value=Name
  Obj._TextLabel=TextLbl
  Obj._Set=function(Value)
   Obj.Value=tostring(Value)
   TextLbl.Text=Obj.Value
   Obj:_Fire(Obj.Value)
  end
  function Obj:SetText(Value)Obj._Set(Value)return Obj end
  AttachPickers(Obj,R,12,TextLbl)
  RegisterElement(Obj)
  return Obj
 end
 C.AddLabel=C.CreateLabel
 function C:CreateParagraph(Title,Desc)
  if type(Title)=="table"then
   Desc=Title.Desc or Title.Description or Title.Content
   Title=Title.Title or Title.Name
  end
  Desc=tostring(Desc or"")
  local Lines=math.max(1,math.ceil(#Desc/58))
  local R=Outer(46+Lines*16)
  Lbl(R,Title,UDim2.new(1,-24,0,22),UDim2.new(0,12,0,8),14)
  local D=Lbl(R,Desc,UDim2.new(1,-24,0,Lines*16+4),UDim2.new(0,12,0,30),12,false)
  D.TextWrapped=true
  D.TextYAlignment=Enum.TextYAlignment.Top
  D.TextTruncate=Enum.TextTruncate.None
  return R
 end
 C.AddParagraph=C.CreateParagraph
 function C:CreateDivider()
  local R=Outer(10,true)
  local Line=Mk("Frame",{Size=UDim2.new(1,-8,0,1),Position=UDim2.new(0,4,.5,0),BorderSizePixel=0},R)
  ThemeReg(Line,"Stroke","BackgroundColor3")
  return R
 end
 C.AddDivider=C.CreateDivider

 function C:CreateButton(Index,Opts)
  if type(Index)=="string"and type(Opts)=="function"then
   Opts={Text=Index,Callback=Opts}
   Index=nil
  else
   Index,Opts=Normalize(Index,Opts)
  end
  Opts.Callback=Opts.Callback or Opts.Func
  local R=Outer(42,true)
  local Btn=Mk("TextButton",{Size=UDim2.new(1,0,1,0),BorderSizePixel=0},R)
  BtnStyle(Btn,Opts.Name,14)
  Corn(Btn,10)
  FrameTheme(Btn,"Element")
  WhiteStroke(Btn,1,0)
  local Obj=NewElement("Button",Index,Opts,R)
  Obj._Button=Btn
  local ClickCount=0
  Btn.MouseButton1Click:Connect(function()
   if Opts.DoubleClick then
    ClickCount+=1
    if ClickCount<2 then
     Btn.Text="Click again?"
     task.delay(.8,function()
      ClickCount=0
      Btn.Text=Opts.Name
     end)
     return
    end
    ClickCount=0
    Btn.Text=Opts.Name
   end
   if Opts.Callback then pcall(Opts.Callback)end
  end)
  function Obj:AddButton(SubIndex,SubOpts)
   if type(SubIndex)=="string"and type(SubOpts)=="function"then
    SubOpts={Text=SubIndex,Callback=SubOpts}
    SubIndex=nil
   else
    SubIndex,SubOpts=Normalize(SubIndex,SubOpts)
   end
   SubOpts.Callback=SubOpts.Callback or SubOpts.Func
   Btn.Size=UDim2.new(.5,-4,1,0)
   local Sub=Mk("TextButton",{Size=UDim2.new(.5,-4,1,0),Position=UDim2.new(.5,4,0,0),BorderSizePixel=0},R)
   BtnStyle(Sub,SubOpts.Name,14)
   Corn(Sub,10)
   FrameTheme(Sub,"Element")
   WhiteStroke(Sub,1,0)
   local SubObj=NewElement("Button",SubIndex,SubOpts,R)
   SubObj._Button=Sub
   Sub.MouseButton1Click:Connect(function()
    if SubOpts.Callback then pcall(SubOpts.Callback)end
   end)
   SubObj.AddButton=Obj.AddButton
   return SubObj
  end
  RegisterElement(Obj)
  return Obj
 end
 C.AddButton=C.CreateButton

 function C:CreateToggle(Index,Opts)
  Index,Opts=Normalize(Index,Opts)
  local State=Opts.Default==true
  local R=Outer(42)
  local TextLbl=Lbl(R,Opts.Name,UDim2.new(1,-80,1,0),UDim2.new(0,12,0,0),14)
  local Track=Mk("TextButton",{Size=UDim2.new(0,48,0,26),Position=UDim2.new(1,-60,.5,-13),Text="",AutoButtonColor=false,BorderSizePixel=0,ClipsDescendants=true},R)
  Corn(Track,13)
  FrameTheme(Track,"Frame")
  WhiteStroke(Track,1,0)
  local Knob=Mk("Frame",{Size=UDim2.new(0,20,0,20),BorderSizePixel=0,ClipsDescendants=true},Track)
  Corn(Knob,10)
  WhiteStroke(Knob,1,0)
  local Obj=NewElement("Toggle",Index,Opts,R)
  Obj.Value=State
  local function Paint()
   Knob.BackgroundColor3=State and RGB(0,255,90)or RGB(255,45,45)
   Knob.Position=State and UDim2.new(1,-23,.5,-10)or UDim2.new(0,3,.5,-10)
  end
  Obj._Set=function(Value)
   State=Value==true
   Obj.Value=State
   Paint()
   Obj:_Fire(State)
  end
  Paint()
  Track.MouseButton1Click:Connect(function()Obj._Set(not State)end)
  R.InputBegan:Connect(function(Inp)
   if Inp.UserInputType==Enum.UserInputType.MouseButton1 and Inp.Position.X<Track.AbsolutePosition.X-40 then
    Obj._Set(not State)
   end
  end)
  AttachPickers(Obj,R,66,TextLbl)
  RegisterElement(Obj)
  return Obj
 end
 C.AddToggle=C.CreateToggle

 function C:CreateSlider(Index,Opts)
  Index,Opts=Normalize(Index,Opts)
  local Min,Max=Opts.Min or 0,Opts.Max or 100
  local Rounding=Opts.Rounding or 0
  local Val=math.clamp(Opts.Default or Min,Min,Max)
  local R=Outer(68)
  Lbl(R,Opts.Name,UDim2.new(1,-110,0,22),UDim2.new(0,12,0,6),14)
  local ValLbl=Lbl(R,"",UDim2.new(0,90,0,22),UDim2.new(1,-102,0,6),14,true,Enum.TextXAlignment.Right)
  local BarBg=Mk("Frame",{Size=UDim2.new(1,-24,0,8),Position=UDim2.new(0,12,0,48),BorderSizePixel=0,ClipsDescendants=true},R)
  Corn(BarBg,4)
  FrameTheme(BarBg,"Frame")
  local BarStroke=Mk("UIStroke",{Color=RGB(120,120,120),Thickness=1,Transparency=0,ApplyStrokeMode=Enum.ApplyStrokeMode.Border},BarBg)
  local Fill=Mk("Frame",{Size=UDim2.new(0,0,1,0),BorderSizePixel=0,ClipsDescendants=true},BarBg)
  Corn(Fill,4)
  ThemeReg(Fill,"Accent","BackgroundColor3")
  local Hit=Mk("TextButton",{Size=UDim2.new(1,0,0,30),Position=UDim2.new(0,0,0,-11),BackgroundTransparency=1,Text="",AutoButtonColor=false,BorderSizePixel=0},BarBg)
  local Obj=NewElement("Slider",Index,Opts,R)
  Obj.Value=Val
  local function Format()
   local Text
   if Rounding>0 then Text=string.format("%."..Rounding.."f",Val)else Text=tostring(math.floor(Val+.5))end
   if Opts.Suffix then Text=Text..Opts.Suffix end
   if not Opts.HideMax and not Opts.Compact then Text=Text.." / "..tostring(Max)end
   ValLbl.Text=Text
  end
  Obj._Set=function(NewVal)
   local Mult=10^Rounding
   Val=math.clamp(math.floor(tonumber(NewVal)*Mult+.5)/Mult,Min,Max)
   Obj.Value=Val
   Fill.Size=UDim2.new(Max>Min and(Val-Min)/(Max-Min)or 0,0,1,0)
   Format()
   Obj:_Fire(Val)
  end
  Fill.Size=UDim2.new(Max>Min and(Val-Min)/(Max-Min)or 0,0,1,0)
  Format()
  local Sliding=false
  local function SlideTo(PosX)
   local Rel=math.clamp((PosX-BarBg.AbsolutePosition.X)/math.max(BarBg.AbsoluteSize.X,1),0,1)
   Obj._Set(Min+Rel*(Max-Min))
  end
  Hit.InputBegan:Connect(function(Inp)
   if Inp.UserInputType==Enum.UserInputType.MouseButton1 or Inp.UserInputType==Enum.UserInputType.Touch then
    Sliding=true
    BarStroke.Color=RGB(255,255,255)
    SlideTo(Inp.Position.X)
   end
  end)
  Conn(UIS.InputChanged,function(Inp)
   if Sliding and(Inp.UserInputType==Enum.UserInputType.MouseMovement or Inp.UserInputType==Enum.UserInputType.Touch)then
    SlideTo(Inp.Position.X)
   end
  end)
  Conn(UIS.InputEnded,function()
   Sliding=false
   BarStroke.Color=RGB(120,120,120)
  end)
  RegisterElement(Obj)
  return Obj
 end
 C.AddSlider=C.CreateSlider

 function C:CreateDropdown(Index,Opts)
  Index,Opts=Normalize(Index,Opts)
  local Values=Opts.Values or Opts.Options or{}
  if Opts.SpecialType=="Player"then
   Values={}
   for _,P in ipairs(Plrs:GetPlayers())do
    if P~=Plr then table.insert(Values,P.Name)end
   end
  end
  local Multi=Opts.Multi==true
  local Selected
  if Multi then
   Selected={}
   if type(Opts.Default)=="table"then
    for K,V in pairs(Opts.Default)do Selected[K]=V end
   elseif Opts.Default then
    Selected[Values[Opts.Default]or Opts.Default]=true
   end
  else
   if type(Opts.Default)=="number"then Selected=Values[Opts.Default]else Selected=Opts.Default or Values[1]end
  end
  local R=Outer(42)
  R.ZIndex=2
  local NameLbl=Lbl(R,Opts.Name,UDim2.new(1,-190,1,0),UDim2.new(0,12,0,0),14)
  NameLbl.ZIndex=3
  local DropFrame=Mk("Frame",{Size=UDim2.new(0,170,0,30),Position=UDim2.new(1,-182,.5,-15),BorderSizePixel=0,ZIndex=3,ClipsDescendants=true},R)
  Corn(DropFrame,9)
  FrameTheme(DropFrame,"Element")
  WhiteStroke(DropFrame,2,0)
  local DropLbl=Lbl(DropFrame,"",UDim2.new(1,-34,1,0),UDim2.new(0,10,0,0),13)
  DropLbl.ZIndex=4
  local Chevron=Lbl(DropFrame,"v",UDim2.new(0,24,1,0),UDim2.new(1,-26,0,0),13,true,Enum.TextXAlignment.Center)
  Chevron.ZIndex=4
  local DropBtn=Mk("TextButton",{Size=UDim2.new(1,0,1,0),BackgroundTransparency=1,Text="",AutoButtonColor=false,BorderSizePixel=0,ZIndex=5},DropFrame)
  local List=Mk("ScrollingFrame",{Size=UDim2.new(0,170,0,0),Position=UDim2.new(0,0,0,0),BorderSizePixel=0,Visible=false,ClipsDescendants=true,ZIndex=120,ScrollBarThickness=3,CanvasSize=UDim2.new(0,0,0,0)},Lib.ScreenGui or R)
  Corn(List,9)
  FrameTheme(List,"Frame")
  WhiteStroke(List,2,0)
  local ListLayout=Mk("UIListLayout",{Padding=UDim.new(0,2),SortOrder=Enum.SortOrder.LayoutOrder},List)
  local Obj=NewElement("Dropdown",Index,Opts,R)
  Obj.Value=Selected
  Obj.Values=Values
  local Rebuild
  local function Display()
   if Multi then
    local Names={}
    for K,V in pairs(Selected)do if V then table.insert(Names,tostring(K))end end
    table.sort(Names)
    DropLbl.Text=#Names>0 and table.concat(Names,", ")or"None"
   else
    DropLbl.Text=tostring(Selected or"None")
   end
  end
  local function PositionList()
   local W=math.max(DropFrame.AbsoluteSize.X,120)
   List.Size=UDim2.new(0,W,0,List.Size.Y.Offset)
   List.Position=UDim2.new(0,DropFrame.AbsolutePosition.X+DropFrame.AbsoluteSize.X-W,0,DropFrame.AbsolutePosition.Y+DropFrame.AbsoluteSize.Y+4)
  end
  local function AncestorVisible()
   local Current=DropFrame
   while Current and Current~=Lib.ScreenGui do
    if Current:IsA("GuiObject")and not Current.Visible then return false end
    Current=Current.Parent
   end
   return true
  end
  local function Close(Instant)
   if Lib._OpenDropdown==Obj then Lib._OpenDropdown=nil end
   if List.Visible then
    if Instant then
     List.Visible=false
     List.Size=UDim2.new(0,List.Size.X.Offset,0,0)
    else
     TweenSvc:Create(List,TweenInfo.new(.16,Enum.EasingStyle.Quad,Enum.EasingDirection.In),{Size=UDim2.new(0,List.Size.X.Offset,0,0)}):Play()
     task.delay(.17,function()List.Visible=false end)
    end
   end
  end
  Obj.CloseDropdown=Close
  Conn(RunSvc.RenderStepped,function()
   if List.Visible then
    if not AncestorVisible()then
     Close(true)
    else
     PositionList()
    end
   end
  end)
  Obj._Set=function(Value)
   if Multi then
    if type(Value)=="table"then
     Selected={}
     for K,V in pairs(Value)do Selected[K]=V end
    else
     Selected[Value]=not Selected[Value]
    end
   else
    if type(Value)=="number"then Value=Values[Value]end
    Selected=Value
    Close()
   end
   Obj.Value=Selected
   Display()
   if Rebuild then Rebuild()end
   Obj:_Fire(Selected)
  end
  Rebuild=function()
   local Scale=math.clamp(DropFrame.AbsoluteSize.Y/30,.5,1)
   local ItemH=math.floor(30*Scale)
   for _,Child in ipairs(List:GetChildren())do
    if Child:IsA("TextButton")then Child:Destroy()end
   end
   for I,Value in ipairs(Values)do
    local IsSelected=Multi and Selected[Value]==true or not Multi and Selected==Value
    local B=Mk("TextButton",{Size=UDim2.new(1,-4,0,ItemH),BorderSizePixel=0,ZIndex=121,LayoutOrder=I},List)
    BtnStyle(B,(IsSelected and"✓ "or"   ")..tostring(Value),math.max(11,math.floor(13*Scale)))
    B.TextXAlignment=Enum.TextXAlignment.Left
    Corn(B,8)
    FrameTheme(B,"Element")
    WhiteStroke(B,1,0)
    B.MouseButton1Click:Connect(function()Obj._Set(Value)end)
   end
   List.CanvasSize=UDim2.new(0,0,0,#Values*(ItemH+2))
   return ItemH
  end
  function Obj:SetValues(NewValues)
   Values=NewValues or{}
   Obj.Values=Values
   Rebuild()
   Display()
   return Obj
  end
  Obj.Refresh=Obj.SetValues
  Rebuild()
  Display()
  DropBtn.MouseButton1Click:Connect(function()
   if List.Visible then
    Close()
   else
    if Lib._OpenDropdown and Lib._OpenDropdown~=Obj and Lib._OpenDropdown.CloseDropdown then
     Lib._OpenDropdown.CloseDropdown(true)
    end
    Lib._OpenDropdown=Obj
    local ItemH=Rebuild()
    List.Size=UDim2.new(0,math.max(DropFrame.AbsoluteSize.X,120),0,0)
    PositionList()
    List.Visible=true
    TweenSvc:Create(List,TweenInfo.new(.2,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{Size=UDim2.new(0,List.Size.X.Offset,0,math.min(#Values*(ItemH+2),180))}):Play()
   end
  end)
  if Opts.SpecialType=="Player"then
   local function RefreshPlayers()
    local NewValues={}
    for _,P in ipairs(Plrs:GetPlayers())do
     if P~=Plr then table.insert(NewValues,P.Name)end
    end
    Obj:SetValues(NewValues)
   end
   Conn(Plrs.PlayerAdded,RefreshPlayers)
   Conn(Plrs.PlayerRemoving,RefreshPlayers)
  end
  RegisterElement(Obj)
  return Obj
 end
 C.AddDropdown=C.CreateDropdown

 function C:CreateTextbox(Index,Opts)
  Index,Opts=Normalize(Index,Opts)
  local R=Outer(42)
  Lbl(R,Opts.Name,UDim2.new(1,-220,1,0),UDim2.new(0,12,0,0),14)
  local BoxFrame=Mk("Frame",{Size=UDim2.new(0,200,0,30),Position=UDim2.new(1,-212,.5,-15),BorderSizePixel=0,ClipsDescendants=true},R)
  Corn(BoxFrame,9)
  FrameTheme(BoxFrame,"Frame")
  WhiteStroke(BoxFrame,1,0)
  local Box=Mk("TextBox",{Size=UDim2.new(1,-16,1,0),Position=UDim2.new(0,8,0,0),BackgroundTransparency=1,Text=tostring(Opts.Default or""),PlaceholderText=Opts.Placeholder or"Type here...",Font=Enum.Font.Gotham,TextSize=13,TextXAlignment=Enum.TextXAlignment.Left,TextWrapped=false,TextTruncate=Enum.TextTruncate.AtEnd,ClipsDescendants=true,ClearTextOnFocus=Opts.ClearTextOnFocus==true},BoxFrame)
  TextTheme(Box)
  ThemeReg(Box,"TextOutline","PlaceholderColor3")
  local Obj=NewElement("Input",Index,Opts,R)
  Obj.Value=Box.Text
  Obj._TextBox=Box
  local Silent=false
  local function Clean(Text)
   Text=tostring(Text or"")
   if Opts.Numeric then
    Text=Text:gsub("[^%d%.%-]","")
    local FirstMinus=Text:sub(1,1)=="-"
    Text=Text:gsub("-","")
    if FirstMinus then Text="-"..Text end
    local Parts=string.split(Text,".")
    if #Parts>2 then Text=Parts[1].."."..table.concat(Parts,"",2)end
   end
   if Opts.MaxLength and #Text>Opts.MaxLength then
    Text=Text:sub(1,Opts.MaxLength)
   end
   return Text
  end
  Obj._Set=function(Value)
   Silent=true
   Box.Text=Clean(Value)
   Silent=false
   Obj.Value=Box.Text
   Obj:_Fire(Obj.Value)
  end
  Box:GetPropertyChangedSignal("Text"):Connect(function()
   if Silent then return end
   local Cleaned=Clean(Box.Text)
   if Cleaned~=Box.Text then
    Silent=true
    Box.Text=Cleaned
    Silent=false
   end
   Obj.Value=Box.Text
   if not Opts.Finished then
    Obj:_Fire(Obj.Value)
   end
  end)
  Box.FocusLost:Connect(function(Enter)
   Obj.Value=Box.Text
   if Opts.Finished then
    if Enter then Obj:_Fire(Obj.Value,Enter)end
   elseif Opts.Callback then
    -- Live callback already fired while typing.
   end
   if Opts.OnFinished then pcall(Opts.OnFinished,Obj.Value,Enter)end
  end)
  RegisterElement(Obj)
  return Obj
 end
 C.CreateInput=C.CreateTextbox
 C.AddInput=C.CreateTextbox
 C.AddTextbox=C.CreateTextbox

 function C:CreateKeybind(Index,Opts)
  Index,Opts=Normalize(Index,Opts)
  local R=Outer(42)
  Lbl(R,Opts.Name,UDim2.new(1,-190,1,0),UDim2.new(0,12,0,0),14)
  local Obj=CreateKeyPickerObject(Index,Opts,nil)
  Obj.Row=R
  MakeModeButton(R,Obj,UDim2.new(0,66,0,30),UDim2.new(1,-176,.5,-15))
  MakeKeyButton(R,Obj,UDim2.new(0,92,0,30),UDim2.new(1,-104,.5,-15))
  Obj._RefreshButtons()
  return Obj
 end
 C.CreateKeyPicker=C.CreateKeybind
 C.AddKeybind=C.CreateKeybind
 C.AddKeyPicker=C.CreateKeybind

 function C:CreateColorpicker(Index,Opts)
  Index,Opts=Normalize(Index,Opts)
  local R=Outer(42)
  Lbl(R,Opts.Name,UDim2.new(1,-150,1,0),UDim2.new(0,12,0,0),14)
  local Obj=CreateColorPickerObject(Index,Opts)
  Obj.Row=R
  local Hex=Lbl(R,ColorHex(Obj.Value),UDim2.new(0,72,1,0),UDim2.new(1,-140,0,0),12,true,Enum.TextXAlignment.Right)
  table.insert(Obj._HexLabels,Hex)
  MakeColorButton(R,Obj,UDim2.new(0,52,0,30),UDim2.new(1,-62,.5,-15))
  Obj._RefreshButtons()
  return Obj
 end
 C.CreateColorPicker=C.CreateColorpicker
 C.AddColorpicker=C.CreateColorpicker
 C.AddColorPicker=C.CreateColorpicker

 return C
end

local function EnsureFolder(Path)
 if not makefolder or not isfolder then return false end
 local Current=""
 for Part in string.gmatch(Path,"[^/]+")do
  Current=Current==""and Part or Current.."/"..Part
  if not isfolder(Current)then
   local Ok=pcall(makefolder,Current)
   if not Ok then return false end
  end
 end
 return true
end
local function SafeName(Name)
 return tostring(Name or""):gsub("[^%w%-%_ ]",""):gsub("^%s+",""):gsub("%s+$","")
end
local function ListJsonFiles(Folder)
 local Names={}
 if listfiles and isfolder and isfolder(Folder)then
  local Ok,Files=pcall(listfiles,Folder)
  if Ok then
   for _,Path in ipairs(Files)do
    local Name=tostring(Path):match("([^/\\]+)%.json$")
    if Name then table.insert(Names,Name)end
   end
  end
 end
 table.sort(Names)
 return Names
end

local ThemeManager={Folder="CheapUI",_Pickers={}}
local SaveManager={Folder="CheapUI"}
Lib.ThemeManager=ThemeManager
Lib.SaveManager=SaveManager
function ThemeManager:SetLibrary(NewLib)self.Library=NewLib or Lib end
function SaveManager:SetLibrary(NewLib)self.Library=NewLib or Lib end
function ThemeManager:SetFolder(Folder)self.Folder=Folder end
function SaveManager:SetFolder(Folder)self.Folder=Folder end
function SaveManager:IgnoreThemeSettings()Lib._IgnoreTheme=true end
function SaveManager:SetIgnoreIndexes(Indexes)
 for _,Index in ipairs(Indexes or{})do Lib._SaveIgnore[Index]=true end
end

function ThemeManager:_SyncPickers()
 for Field,Picker in pairs(self._Pickers)do
  if Picker and Lib.Theme[Field]and Picker.Value~=Lib.Theme[Field]then
   Picker.Value=Lib.Theme[Field]
   Picker._H,Picker._S,Picker._V=Picker.Value:ToHSV()
   Picker._RefreshButtons()
  end
 end
end
function ThemeManager:SetTheme(Name)
 return Lib:ApplyTheme(Name)
end
function ThemeManager:SaveTheme(Name)
 Name=SafeName(Name)
 if Name==""or not writefile then
  Lib:Notify({Title="Theme Manager",Content="Nama theme kosong atau executor ga support writefile",Duration=3})
  return false
 end
 EnsureFolder(self.Folder.."/Themes")
 local Data={}
 for K,V in pairs(Lib.Theme)do Data[K]=ColorHex(V)end
 local Ok=pcall(writefile,self.Folder.."/Themes/"..Name..".json",HttpSvc:JSONEncode(Data))
 Lib:Notify({Title="Theme Manager",Content=Ok and"Theme "..Name.." kesimpan"or"Gagal save theme",Duration=3})
 return Ok
end
function ThemeManager:LoadTheme(Name)
 Name=SafeName(Name)
 if not readfile or not isfile or not isfile(self.Folder.."/Themes/"..Name..".json")then
  Lib:Notify({Title="Theme Manager",Content="Theme ga ketemu",Duration=3})
  return false
 end
 local Ok,Data=pcall(function()
  return HttpSvc:JSONDecode(readfile(self.Folder.."/Themes/"..Name..".json"))
 end)
 if not Ok or type(Data)~="table"then return false end
 local Theme={}
 for K,V in pairs(Data)do Theme[K]=HexColor(V)end
 Lib:ApplyTheme(Theme)
 Lib.CurrentTheme=Name
 Lib:Notify({Title="Theme Manager",Content="Theme "..Name.." loaded",Duration=3})
 return true
end
function ThemeManager:DeleteTheme(Name)
 Name=SafeName(Name)
 if delfile and isfile and isfile(self.Folder.."/Themes/"..Name..".json")then
  pcall(delfile,self.Folder.."/Themes/"..Name..".json")
  return true
 end
 return false
end
function ThemeManager:ListThemes()
 return ListJsonFiles(self.Folder.."/Themes")
end
function ThemeManager:SetAutoloadTheme(Name)
 Name=SafeName(Name)
 if writefile then
  EnsureFolder(self.Folder.."/Themes")
  pcall(writefile,self.Folder.."/Themes/autoload.txt",Name)
  Lib:Notify({Title="Theme Manager",Content="Autoload theme: "..Name,Duration=3})
  return true
 end
 return false
end
function ThemeManager:LoadAutoloadTheme()
 if readfile and isfile and isfile(self.Folder.."/Themes/autoload.txt")then
  local Name=SafeName(readfile(self.Folder.."/Themes/autoload.txt"))
  if Name~=""then return self:LoadTheme(Name)end
 end
 return false
end
function ThemeManager:ApplyToGroupbox(Group)
 local ThemeNames={}
 for Name in pairs(Lib.Themes)do table.insert(ThemeNames,Name)end
 table.sort(ThemeNames)
 local BuiltIn=Group:AddDropdown("CheapTheme_BuiltIn",{
  Text="Built-in Theme",Values=ThemeNames,Default=Lib.CurrentTheme,
  Callback=function(Value)Lib:ApplyTheme(Value)end
 })
 local Fields={{"Accent","Accent"},{"Background","Background"},{"Frame","Frame"},{"Element","Element"},{"Text","Text"},{"TextOutline","Text Outline"},{"Stroke","Stroke"}}
 for _,Field in ipairs(Fields)do
  local Picker=Group:AddLabel(Field[2]):AddColorPicker("CheapTheme_"..Field[1],{
   Default=Lib.Theme[Field[1]],Title=Field[2],
   Callback=function(Color)
    Lib.Theme[Field[1]]=Color
    Lib.CurrentTheme="Custom"
    Lib:ApplyTheme(Lib.Theme,true)
   end
  })
  self._Pickers[Field[1]]=Picker
 end
 local NameInput=Group:AddInput("CheapTheme_Name",{Text="Theme Name",Placeholder="Nama theme...",Finished=true})
 local Saved=Group:AddDropdown("CheapTheme_Saved",{Text="Saved Theme",Values=self:ListThemes(),Default=1})
 Group:AddButton({Text="Save Theme",Callback=function()
  if self:SaveTheme(NameInput.Value)then Saved:SetValues(self:ListThemes())end
 end})
 Group:AddButton({Text="Load Theme",Callback=function()
  if Saved.Value then self:LoadTheme(Saved.Value)end
 end})
 Group:AddButton({Text="Delete Theme",Callback=function()
  if Saved.Value and self:DeleteTheme(Saved.Value)then Saved:SetValues(self:ListThemes())end
 end})
 Group:AddButton({Text="Set Autoload Theme",Callback=function()
  if Saved.Value then self:SetAutoloadTheme(Saved.Value)end
 end})
 Group:AddButton({Text="Refresh Themes",Callback=function()Saved:SetValues(self:ListThemes())end})
 return Group
end
function ThemeManager:ApplyToTab(Tab)
 local Group=Tab:AddLeftGroupbox("Theme")
 return self:ApplyToGroupbox(Group)
end

local function SerializeElement(Obj)
 if Obj.Type=="Toggle"then return{Type="Toggle",Value=Obj.Value}end
 if Obj.Type=="Slider"then return{Type="Slider",Value=Obj.Value}end
 if Obj.Type=="Dropdown"then return{Type="Dropdown",Value=Obj.Value}end
 if Obj.Type=="Input"then return{Type="Input",Value=Obj.Value}end
 if Obj.Type=="ColorPicker"then return{Type="ColorPicker",Value=ColorHex(Obj.Value),Transparency=Obj.Transparency}end
 if Obj.Type=="KeyPicker"then return{Type="KeyPicker",Value=Obj.Value,Mode=Obj.Mode}end
 return nil
end
function SaveManager:SaveConfig(Name)
 Name=SafeName(Name)
 if Name==""or not writefile then
  Lib:Notify({Title="Save Manager",Content="Nama config kosong atau executor ga support writefile",Duration=3})
  return false
 end
 EnsureFolder(self.Folder.."/Configs")
 local Data={Version=1,Elements={}}
 for Index,Obj in pairs(Lib.Options)do
  local Ignore=Lib._SaveIgnore[Index]
  if Lib._IgnoreTheme and tostring(Index):sub(1,11)=="CheapTheme_"then Ignore=true end
  if tostring(Index):sub(1,12)=="CheapConfig_"then Ignore=true end
  if not Ignore then
   local Saved=SerializeElement(Obj)
   if Saved then Data.Elements[Index]=Saved end
  end
 end
 local Ok=pcall(writefile,self.Folder.."/Configs/"..Name..".json",HttpSvc:JSONEncode(Data))
 Lib:Notify({Title="Save Manager",Content=Ok and"Config "..Name.." kesimpan"or"Gagal save config",Duration=3})
 return Ok
end
function SaveManager:LoadConfig(Name)
 Name=SafeName(Name)
 if not readfile or not isfile or not isfile(self.Folder.."/Configs/"..Name..".json")then
  Lib:Notify({Title="Save Manager",Content="Config ga ketemu",Duration=3})
  return false
 end
 local Ok,Data=pcall(function()
  return HttpSvc:JSONDecode(readfile(self.Folder.."/Configs/"..Name..".json"))
 end)
 if not Ok or type(Data)~="table"or type(Data.Elements)~="table"then return false end
 for Index,Saved in pairs(Data.Elements)do
  local Obj=Lib.Options[Index]
  if Obj and type(Saved)=="table"then
   if Saved.Type=="ColorPicker"then
    Obj:SetValueRGB(HexColor(Saved.Value),Saved.Transparency)
   elseif Saved.Type=="KeyPicker"then
    Obj:SetValue({Saved.Value,Saved.Mode})
   else
    Obj:SetValue(Saved.Value)
   end
  end
 end
 Lib:Notify({Title="Save Manager",Content="Config "..Name.." loaded",Duration=3})
 return true
end
function SaveManager:DeleteConfig(Name)
 Name=SafeName(Name)
 if delfile and isfile and isfile(self.Folder.."/Configs/"..Name..".json")then
  pcall(delfile,self.Folder.."/Configs/"..Name..".json")
  return true
 end
 return false
end
function SaveManager:ListConfigs()
 return ListJsonFiles(self.Folder.."/Configs")
end
function SaveManager:SetAutoloadConfig(Name)
 Name=SafeName(Name)
 if writefile then
  EnsureFolder(self.Folder.."/Configs")
  pcall(writefile,self.Folder.."/Configs/autoload.txt",Name)
  Lib:Notify({Title="Save Manager",Content="Autoload config: "..Name,Duration=3})
  return true
 end
 return false
end
function SaveManager:LoadAutoloadConfig()
 if readfile and isfile and isfile(self.Folder.."/Configs/autoload.txt")then
  local Name=SafeName(readfile(self.Folder.."/Configs/autoload.txt"))
  if Name~=""then return self:LoadConfig(Name)end
 end
 return false
end
function SaveManager:BuildConfigSection(Target)
 local Group=Target
 if Target and Target._IsTab then
  Group=Target:AddRightGroupbox("Config")
 end
 local NameInput=Group:AddInput("CheapConfig_Name",{Text="Config Name",Placeholder="Nama config...",Finished=true})
 local List=Group:AddDropdown("CheapConfig_List",{Text="Config List",Values=self:ListConfigs(),Default=1})
 Group:AddButton({Text="Create / Save Config",Callback=function()
  local Name=NameInput.Value~=""and NameInput.Value or List.Value
  if Name and self:SaveConfig(Name)then List:SetValues(self:ListConfigs())end
 end})
 Group:AddButton({Text="Load Config",Callback=function()
  if List.Value then self:LoadConfig(List.Value)end
 end})
 Group:AddButton({Text="Delete Config",Callback=function()
  if List.Value and self:DeleteConfig(List.Value)then List:SetValues(self:ListConfigs())end
 end})
 Group:AddButton({Text="Set Autoload Config",Callback=function()
  if List.Value then self:SetAutoloadConfig(List.Value)end
 end})
 Group:AddButton({Text="Refresh Configs",Callback=function()List:SetValues(self:ListConfigs())end})
 return Group
end

function Lib:CreateWindow(Opts)
 Opts=Opts or{}
 for _,C in ipairs(Lib._WindowConns)do pcall(function()C:Disconnect()end)end
 Lib._WindowConns={}
 Lib.Flags={}
 Lib.Options={}
 Lib.Toggles={}
 Env.Options=Lib.Options
 Env.Toggles=Lib.Toggles
 Lib._ThemeObjects={}
 Lib._Gradients={}
 Lib._DependencyBoxes={}
 Lib._Keybinds={}
 Lib._ListeningKeybind=nil
 Lib._OpenDropdown=nil
 Lib.Unloaded=false
 local Old=GuiPar:FindFirstChild("CheapUI")
 if Old then Old:Destroy()end
 local LoadOn=Opts.LoadingScreen
 if LoadOn==nil then LoadOn=Opts.Loading end
 if LoadOn==nil and(Opts.LoadingTitle or Opts.LoadingSubtitle)then LoadOn=true end
 LoadOn=LoadOn==true
 local LoadDur=math.clamp(tonumber(Opts.LoadingDuration)or 1.1,0,10)
 local AutoSize=Opts.AutoSize~=false
 local IsLoading=LoadOn
 local ScrGui=Mk("ScreenGui",{Name="CheapUI",ResetOnSpawn=false,IgnoreGuiInset=true,DisplayOrder=999},GuiPar)
 Lib.ScreenGui=ScrGui
 local Main=Mk("Frame",{Size=LoadOn and UDim2.new(0,420,0,110)or UDim2.new(0,520,0,380),AnchorPoint=Vector2.new(.5,.5),Position=UDim2.new(.5,0,.5,0),BorderSizePixel=0,ClipsDescendants=true},ScrGui)
 Corn(Main,14)
 FrameTheme(Main,"Background")
 local MainStroke,MainGrad=GradientStroke(Main,2)
 local Scl=Mk("UIScale",{Scale=1},Main)
 local BaseScale,AnimFactor=1,LoadOn and 1 or .92
 local function ApplyScale()Scl.Scale=BaseScale*AnimFactor end
 local function Fit()
  local Cam=workspace.CurrentCamera
  if Cam then BaseScale=math.clamp(math.min(Cam.ViewportSize.X/560,Cam.ViewportSize.Y/420),.5,1)end
  ApplyScale()
 end
 Fit()
 Conn(workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"),Fit)
 local TitleBar=Mk("Frame",{Size=UDim2.new(1,-16,0,42),Position=UDim2.new(0,8,0,8),BorderSizePixel=0,ClipsDescendants=true},Main)
 Corn(TitleBar,10)
 FrameTheme(TitleBar,"Frame")
 WhiteStroke(TitleBar,1,0)
 Lbl(TitleBar,Opts.Title or Opts.Name or"Cheap UI",UDim2.new(1,-90,1,0),UDim2.new(0,14,0,0),16)
 local MinBtn=Mk("TextButton",{Size=UDim2.new(0,32,0,32),Position=UDim2.new(1,-37,0,5),BorderSizePixel=0},TitleBar)
 BtnStyle(MinBtn,"—",14)
 Corn(MinBtn,9)
 FrameTheme(MinBtn,"Element")
 WhiteStroke(MinBtn,1,0)
 local Holder=Mk("Frame",{Size=UDim2.new(1,-16,1,-122),Position=UDim2.new(0,8,0,58),BorderSizePixel=0,ClipsDescendants=true},Main)
 Corn(Holder,10)
 FrameTheme(Holder,"Frame")
 WhiteStroke(Holder,1,0)
 local TabBar=Mk("Frame",{Size=UDim2.new(1,-16,0,54),Position=UDim2.new(0,8,1,-62),BorderSizePixel=0,ClipsDescendants=true},Main)
 Corn(TabBar,12)
 FrameTheme(TabBar,"Frame")
 WhiteStroke(TabBar,1,0)
 local TabList=Mk("ScrollingFrame",{Size=UDim2.new(1,-12,1,-12),Position=UDim2.new(0,6,0,6),BackgroundTransparency=1,BorderSizePixel=0,ScrollBarThickness=0,CanvasSize=UDim2.new(0,0,0,0),ScrollingDirection=Enum.ScrollingDirection.X,ScrollingEnabled=false,ClipsDescendants=true},TabBar)
 Mk("UIPadding",{PaddingLeft=UDim.new(0,2),PaddingRight=UDim.new(0,10)},TabList)
 local TabLayout=Mk("UIListLayout",{Padding=UDim.new(0,6),SortOrder=Enum.SortOrder.LayoutOrder,FillDirection=Enum.FillDirection.Horizontal,HorizontalAlignment=Enum.HorizontalAlignment.Left},TabList)
 local function TabScale()
  return math.max(Main.AbsoluteSize.X/520,.1)
 end
 local function TabMaxScroll()
  return math.max(TabLayout.AbsoluteContentSize.X+16-TabList.AbsoluteSize.X/TabScale(),0)
 end
 local function UpdateTabCanvas()
  TabList.CanvasSize=UDim2.new(0,TabLayout.AbsoluteContentSize.X+16,0,0)
  TabList.CanvasPosition=Vector2.new(math.clamp(TabList.CanvasPosition.X,0,TabMaxScroll()),0)
 end
 TabLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(UpdateTabCanvas)
 Lib._TabDragMoved=false
 local TabDragStart,TabCanvasStart=nil,0
 local function InsideTabList(Pos)
  local AP,AS=TabList.AbsolutePosition,TabList.AbsoluteSize
  return Pos.X>=AP.X and Pos.X<=AP.X+AS.X and Pos.Y>=AP.Y and Pos.Y<=AP.Y+AS.Y
 end
 Conn(UIS.InputBegan,function(Inp)
  if Main.Visible and(Inp.UserInputType==Enum.UserInputType.MouseButton1 or Inp.UserInputType==Enum.UserInputType.Touch)and InsideTabList(Inp.Position)then
   TabDragStart=Inp.Position
   TabCanvasStart=TabList.CanvasPosition.X
  end
 end)
 Conn(UIS.InputChanged,function(Inp)
  if TabDragStart and(Inp.UserInputType==Enum.UserInputType.MouseMovement or Inp.UserInputType==Enum.UserInputType.Touch)then
   local DeltaX=(Inp.Position.X-TabDragStart.X)/TabScale()
   if math.abs(DeltaX)>6 then Lib._TabDragMoved=true end
   TabList.CanvasPosition=Vector2.new(math.clamp(TabCanvasStart-DeltaX,0,TabMaxScroll()),0)
  elseif Inp.UserInputType==Enum.UserInputType.MouseWheel and Main.Visible and InsideTabList(Inp.Position)then
   TabList.CanvasPosition=Vector2.new(math.clamp(TabList.CanvasPosition.X-Inp.Position.Z*46,0,TabMaxScroll()),0)
  end
 end)
 Conn(UIS.InputEnded,function(Inp)
  if TabDragStart and(Inp.UserInputType==Enum.UserInputType.MouseButton1 or Inp.UserInputType==Enum.UserInputType.Touch)then
   TabDragStart=nil
   if Lib._TabDragMoved then
    task.delay(.12,function()Lib._TabDragMoved=false end)
   end
  end
 end)
 local Tooltip=Mk("Frame",{Size=UDim2.new(0,110,0,26),AnchorPoint=Vector2.new(.5,1),Position=UDim2.new(.5,0,1,-68),BorderSizePixel=0,Visible=false,ZIndex=30,ClipsDescendants=true},Main)
 Corn(Tooltip,8)
 FrameTheme(Tooltip,"Element")
 WhiteStroke(Tooltip,1,0)
 local TooltipLbl=Lbl(Tooltip,"",UDim2.new(1,0,1,0),UDim2.new(0,0,0,0),12,true,Enum.TextXAlignment.Center)
 local FloatBtn=Mk("TextButton",{Size=UDim2.new(0,54,0,54),AnchorPoint=Vector2.new(.5,.5),Position=UDim2.new(.5,0,.5,0),BorderSizePixel=0,Visible=false,ZIndex=50},ScrGui)
 BtnStyle(FloatBtn,"UI",16)
 FloatBtn.Font=Enum.Font.GothamBlack
 Corn(FloatBtn,27)
 FrameTheme(FloatBtn,"Background")
 GradientStroke(FloatBtn,2)
 local Watermark=Mk("Frame",{Size=UDim2.new(0,260,0,30),AnchorPoint=Vector2.new(.5,0),Position=UDim2.new(.5,0,0,10),BorderSizePixel=0,Visible=false,ZIndex=40,ClipsDescendants=true},ScrGui)
 Corn(Watermark,9)
 FrameTheme(Watermark,"Background")
 GradientStroke(Watermark,1.5)
 local WatermarkLbl=Lbl(Watermark,"Cheap UI",UDim2.new(1,-16,1,0),UDim2.new(0,8,0,0),12,true,Enum.TextXAlignment.Center)
 Lib.Watermark=Watermark
 function Lib:SetWatermark(Text)WatermarkLbl.Text=tostring(Text)end
 function Lib:SetWatermarkVisibility(Visible)Watermark.Visible=Visible==true end
 local KeybindFrame=Mk("Frame",{Size=UDim2.new(0,220,0,34),Position=UDim2.new(0,10,0,10),BorderSizePixel=0,Visible=false,ZIndex=40,ClipsDescendants=true},ScrGui)
 Corn(KeybindFrame,9)
 FrameTheme(KeybindFrame,"Background")
 GradientStroke(KeybindFrame,1.5)
 Lbl(KeybindFrame,"Keybinds",UDim2.new(1,-16,0,20),UDim2.new(0,8,0,2),12)
 local KeyList=Lbl(KeybindFrame,"",UDim2.new(1,-16,1,-22),UDim2.new(0,8,0,20),11,false)
 KeyList.Name="List"
 KeyList.TextYAlignment=Enum.TextYAlignment.Top
 KeyList.TextTruncate=Enum.TextTruncate.None
 Lib.KeybindFrame=KeybindFrame
 function Lib:SetKeybindVisibility(Visible)
  KeybindFrame.Visible=Visible==true
  UpdateKeybindFrame()
 end

 local LoadFrame,LoadCover,LoadTitle,LoadSub,LoadDots
 if LoadOn then
  TitleBar.Visible=false
  Holder.Visible=false
  TabBar.Visible=false
  LoadCover=Mk("Frame",{Size=UDim2.new(1,0,1,0),BorderSizePixel=0,ClipsDescendants=true,ZIndex=5},Main)
  Corn(LoadCover,14)
  FrameTheme(LoadCover,"Background")
  LoadFrame=Mk("Frame",{Size=UDim2.new(1,0,1,0),BackgroundTransparency=1,BorderSizePixel=0,ClipsDescendants=true,ZIndex=6},Main)
  LoadTitle=Lbl(LoadFrame,Opts.LoadingTitle or Opts.Title or"Cheap UI",UDim2.new(1,-36,0,32),UDim2.new(0,18,0,14),22)
  LoadSub=Lbl(LoadFrame,Opts.LoadingSubtitle or"Interface Suite",UDim2.new(1,-36,0,22),UDim2.new(0,18,0,48),14,false)
  LoadDots=Lbl(LoadFrame,".",UDim2.new(1,-36,0,22),UDim2.new(0,18,0,72),18)
  for _,L in ipairs({LoadTitle,LoadSub,LoadDots})do
   L.TextTransparency=1
   L.TextStrokeTransparency=1
  end
 end

 local Win={Tabs={},First=true,_Active=nil}
 Lib.Window=Win
 local function UpdateWindowHeight()
  if IsLoading or not Win._Active then return end
  local Target=380
  if AutoSize then
   local Content=Win._Active._Layout.AbsoluteContentSize.Y
   Target=math.clamp(Content+138,230,380)
  end
  if math.abs(Main.Size.Y.Offset-Target)>1 then
   TweenSvc:Create(Main,TweenInfo.new(.25,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{Size=UDim2.new(0,520,0,Target)}):Play()
  end
 end
 Lib._UpdateWindowHeight=UpdateWindowHeight
 Win.UpdateHeight=UpdateWindowHeight

 local function ToggleUI()
  if IsLoading then return end
  if Main.Visible then
   local Tween=TweenSvc:Create(Scl,TweenInfo.new(.18,Enum.EasingStyle.Quad,Enum.EasingDirection.In),{Scale=BaseScale*.92})
   Tween:Play()
   Tween.Completed:Connect(function()
    Main.Visible=false
    FloatBtn.Visible=true
    AnimFactor=.92
    ApplyScale()
   end)
  else
   Main.Visible=true
   FloatBtn.Visible=false
   AnimFactor=.92
   ApplyScale()
   TweenSvc:Create(Scl,TweenInfo.new(.22,Enum.EasingStyle.Back,Enum.EasingDirection.Out),{Scale=BaseScale}):Play()
   task.delay(.23,function()AnimFactor=1 ApplyScale()end)
  end
 end
 Win.Toggle=ToggleUI
 Lib.ToggleUI=ToggleUI
 MinBtn.MouseButton1Click:Connect(ToggleUI)

 local DragObj,DragStart,DragPos
 TitleBar.InputBegan:Connect(function(Inp)
  if Inp.UserInputType==Enum.UserInputType.MouseButton1 or Inp.UserInputType==Enum.UserInputType.Touch then
   DragObj,DragStart,DragPos=Main,Inp.Position,Main.Position
  end
 end)
 local FloatDrag,FloatMoved,FloatStart,FloatPos
 FloatBtn.InputBegan:Connect(function(Inp)
  if Inp.UserInputType==Enum.UserInputType.MouseButton1 or Inp.UserInputType==Enum.UserInputType.Touch then
   FloatDrag,FloatMoved,FloatStart,FloatPos=true,false,Inp.Position,FloatBtn.Position
  end
 end)
 Conn(UIS.InputChanged,function(Inp)
  if FloatDrag and(Inp.UserInputType==Enum.UserInputType.MouseMovement or Inp.UserInputType==Enum.UserInputType.Touch)then
   local Delta=Inp.Position-FloatStart
   if Delta.Magnitude>4 then
    FloatMoved=true
    local Cam=workspace.CurrentCamera
    local OffX,OffY=FloatPos.X.Offset+Delta.X,FloatPos.Y.Offset+Delta.Y
    if Cam then
     OffX=math.clamp(OffX,-Cam.ViewportSize.X/2+27,Cam.ViewportSize.X/2-27)
     OffY=math.clamp(OffY,-Cam.ViewportSize.Y/2+27,Cam.ViewportSize.Y/2-27)
    end
    FloatBtn.Position=UDim2.new(FloatPos.X.Scale,OffX,FloatPos.Y.Scale,OffY)
   end
  elseif DragObj and(Inp.UserInputType==Enum.UserInputType.MouseMovement or Inp.UserInputType==Enum.UserInputType.Touch)then
   local Delta=Inp.Position-DragStart
   DragObj.Position=UDim2.new(DragPos.X.Scale,DragPos.X.Offset+Delta.X,DragPos.Y.Scale,DragPos.Y.Offset+Delta.Y)
  end
  if Lib._ColorDrag and Lib._ColorDragMove then
   Lib._ColorDragMove(Inp)
  end
 end)
 Conn(UIS.InputEnded,function(Inp)
  if FloatDrag and(Inp.UserInputType==Enum.UserInputType.MouseButton1 or Inp.UserInputType==Enum.UserInputType.Touch)then
   local WasMoved=FloatMoved
   FloatDrag,FloatMoved=false,false
   if not WasMoved then ToggleUI()end
  end
  DragObj=nil
  Lib._ColorDrag=nil
  for _,Bind in ipairs(Lib._Keybinds)do
   local Name=nil
   if Inp.UserInputType==Enum.UserInputType.MouseButton1 then Name="MB1"end
   if Inp.UserInputType==Enum.UserInputType.MouseButton2 then Name="MB2"end
   if Inp.UserInputType==Enum.UserInputType.MouseButton3 then Name="MB3"end
   if Inp.UserInputType==Enum.UserInputType.Keyboard then Name=Inp.KeyCode.Name end
   if Name and Bind.Value==Name and Bind.Mode=="Hold"then Bind:_Press(false)end
  end
 end)
 Conn(UIS.InputBegan,function(Inp,GameProcessed)
  local InputName=nil
  if Inp.UserInputType==Enum.UserInputType.MouseButton1 then InputName="MB1"end
  if Inp.UserInputType==Enum.UserInputType.MouseButton2 then InputName="MB2"end
  if Inp.UserInputType==Enum.UserInputType.MouseButton3 then InputName="MB3"end
  if Inp.UserInputType==Enum.UserInputType.Keyboard then InputName=Inp.KeyCode.Name end
  if Lib._ListeningKeybind then
   if InputName=="Escape"then
    Lib._ListeningKeybind=nil
    UpdateKeybindFrame()
    for _,Bind in ipairs(Lib._Keybinds)do Bind._RefreshButtons()end
    return
   end
   if InputName then
    local Bind=Lib._ListeningKeybind
    Lib._ListeningKeybind=nil
    if InputName=="Backspace"or InputName=="Delete"then InputName="None"end
    Bind:SetValue({InputName,Bind.Mode})
    return
   end
  end
  if UIS:GetFocusedTextBox()then return end
  if InputName then
   for _,Bind in ipairs(Lib._Keybinds)do
    if Bind.Value==InputName then Bind:_Press(true)end
   end
  end
  if not GameProcessed then
   local MenuKey="RightShift"
   if Lib.ToggleKeybind and Lib.ToggleKeybind.Value then MenuKey=Lib.ToggleKeybind.Value end
   if InputName==MenuKey then ToggleUI()end
  end
 end)

 local T=0
 Conn(RunSvc.RenderStepped,function(Dt)
  T+=Dt
  local Rot=(T*65)%360
  local Off=Vector2.new(math.sin(T*1.8)*.35,math.cos(T*1.4)*.25)
  for _,G in ipairs(Lib._Gradients)do
   if G.Parent then
    G.Rotation=Rot
    G.Offset=Off
   end
  end
  if MainStroke.Parent then MainStroke.Thickness=2+math.sin(T*3)*.35 end
 end)

 -- Colorpicker popup
 local Popup=Mk("Frame",{Size=UDim2.new(0,300,0,372),AnchorPoint=Vector2.new(.5,.5),Position=UDim2.new(.5,0,.5,0),BorderSizePixel=0,Visible=false,ZIndex=80,ClipsDescendants=true},ScrGui)
 Corn(Popup,12)
 FrameTheme(Popup,"Background")
 GradientStroke(Popup,2)
 local PopupTitle=Lbl(Popup,"Color Picker",UDim2.new(1,-70,0,30),UDim2.new(0,12,0,6),15)
 PopupTitle.ZIndex=81
 local PopupClose=Mk("TextButton",{Size=UDim2.new(0,30,0,30),Position=UDim2.new(1,-38,0,5),BorderSizePixel=0,ZIndex=81},Popup)
 BtnStyle(PopupClose,"X",13)
 Corn(PopupClose,8)
 FrameTheme(PopupClose,"Element")
 WhiteStroke(PopupClose,1,0)
 PopupClose.MouseButton1Click:Connect(function()Popup.Visible=false end)
 local SVBox=Mk("Frame",{Size=UDim2.new(1,-24,0,170),Position=UDim2.new(0,12,0,42),BorderSizePixel=0,ZIndex=81,ClipsDescendants=true},Popup)
 Corn(SVBox,8)
 WhiteStroke(SVBox,1,0)
 local SVWhite=Mk("Frame",{Size=UDim2.new(1,0,1,0),BackgroundColor3=RGB(255,255,255),BorderSizePixel=0,ZIndex=82},SVBox)
 local SVWhiteGrad=Mk("UIGradient",{Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(1,1)})},SVWhite)
 local SVBlack=Mk("Frame",{Size=UDim2.new(1,0,1,0),BackgroundColor3=RGB(0,0,0),BorderSizePixel=0,ZIndex=83},SVBox)
 Mk("UIGradient",{Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,1),NumberSequenceKeypoint.new(1,0)})},SVBlack)
 local SVCursor=Mk("Frame",{Size=UDim2.new(0,12,0,12),AnchorPoint=Vector2.new(.5,.5),BackgroundTransparency=1,BorderSizePixel=0,ZIndex=84},SVBox)
 Corn(SVCursor,6)
 WhiteStroke(SVCursor,2,0)
 local HueBar=Mk("Frame",{Size=UDim2.new(1,-24,0,18),Position=UDim2.new(0,12,0,222),BorderSizePixel=0,ZIndex=81,ClipsDescendants=true},Popup)
 Corn(HueBar,8)
 WhiteStroke(HueBar,1,0)
 Mk("UIGradient",{Color=ColorSequence.new({
  ColorSequenceKeypoint.new(0,RGB(255,0,0)),ColorSequenceKeypoint.new(.17,RGB(255,255,0)),
  ColorSequenceKeypoint.new(.33,RGB(0,255,0)),ColorSequenceKeypoint.new(.5,RGB(0,255,255)),
  ColorSequenceKeypoint.new(.67,RGB(0,0,255)),ColorSequenceKeypoint.new(.83,RGB(255,0,255)),
  ColorSequenceKeypoint.new(1,RGB(255,0,0))
 })},HueBar)
 local HueCursor=Mk("Frame",{Size=UDim2.new(0,8,1,0),AnchorPoint=Vector2.new(.5,0),BackgroundColor3=RGB(255,255,255),BorderSizePixel=0,ZIndex=82},HueBar)
 local AlphaBar=Mk("Frame",{Size=UDim2.new(1,-24,0,18),Position=UDim2.new(0,12,0,250),BorderSizePixel=0,ZIndex=81,ClipsDescendants=true},Popup)
 Corn(AlphaBar,8)
 WhiteStroke(AlphaBar,1,0)
 local AlphaGrad=Mk("UIGradient",{Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,1),NumberSequenceKeypoint.new(1,0)})},AlphaBar)
 local AlphaCursor=Mk("Frame",{Size=UDim2.new(0,8,1,0),AnchorPoint=Vector2.new(.5,0),BackgroundColor3=RGB(255,255,255),BorderSizePixel=0,ZIndex=82},AlphaBar)
 local function PopupInput(PosX,Width,Placeholder)
  local Frame=Mk("Frame",{Size=UDim2.new(0,Width,0,30),Position=UDim2.new(0,PosX,0,280),BorderSizePixel=0,ZIndex=81,ClipsDescendants=true},Popup)
  Corn(Frame,8)
  FrameTheme(Frame,"Element")
  WhiteStroke(Frame,1,0)
  local Box=Mk("TextBox",{Size=UDim2.new(1,-10,1,0),Position=UDim2.new(0,5,0,0),BackgroundTransparency=1,Text="",PlaceholderText=Placeholder,Font=Enum.Font.GothamBold,TextSize=12,ClearTextOnFocus=false,ZIndex=82},Frame)
  TextTheme(Box)
  return Box
 end
 local RBox=PopupInput(12,52,"R")
 local GBox=PopupInput(70,52,"G")
 local BBox=PopupInput(128,52,"B")
 local HexBox=PopupInput(186,102,"#00FF5A")
 local Presets={RGB(0,255,90),RGB(255,45,45),RGB(0,170,255),RGB(255,190,40),RGB(180,80,255),RGB(255,255,255),RGB(0,0,0),RGB(255,105,180)}
 for I,Color in ipairs(Presets)do
  local B=Mk("TextButton",{Size=UDim2.new(0,30,0,30),Position=UDim2.new(0,12+(I-1)*35,0,322),Text="",AutoButtonColor=false,BackgroundColor3=Color,BorderSizePixel=0,ZIndex=81},Popup)
  Corn(B,8)
  WhiteStroke(B,1,0)
  B.MouseButton1Click:Connect(function()
   local Picker=Lib._ColorPopupPicker
   if Picker then Picker:SetValueRGB(Color,Picker.Transparency)end
  end)
 end
 local function RefreshPopup()
  local Picker=Lib._ColorPopupPicker
  if not Picker then return end
  PopupTitle.Text=Picker.Options.Title or Picker.Options.Name or"Color Picker"
  SVBox.BackgroundColor3=Color3.fromHSV(Picker._H,1,1)
  SVCursor.Position=UDim2.new(Picker._S,0,1-Picker._V,0)
  HueCursor.Position=UDim2.new(Picker._H,0,0,0)
  AlphaBar.BackgroundColor3=Picker.Value
  AlphaBar.Visible=Picker.Transparency~=nil
  AlphaCursor.Position=UDim2.new(1-(Picker.Transparency or 0),0,0,0)
  if not RBox:IsFocused()then RBox.Text=tostring(math.floor(Picker.Value.R*255+.5))end
  if not GBox:IsFocused()then GBox.Text=tostring(math.floor(Picker.Value.G*255+.5))end
  if not BBox:IsFocused()then BBox.Text=tostring(math.floor(Picker.Value.B*255+.5))end
  if not HexBox:IsFocused()then HexBox.Text=ColorHex(Picker.Value)end
 end
 Lib._RefreshColorPopup=RefreshPopup
 Lib._OpenColorPopup=function(Picker)
  Lib._ColorPopupPicker=Picker
  Popup.Visible=true
  RefreshPopup()
 end
 local function PopupDrag(Frame,Kind)
  Frame.InputBegan:Connect(function(Inp)
   if Inp.UserInputType==Enum.UserInputType.MouseButton1 or Inp.UserInputType==Enum.UserInputType.Touch then
    Lib._ColorDrag=Kind
    Lib._ColorDragMove(Inp)
   end
  end)
 end
 Lib._ColorDragMove=function(Inp)
  local Picker=Lib._ColorPopupPicker
  if not Picker or not Lib._ColorDrag then return end
  if Lib._ColorDrag=="SV"then
   local X=math.clamp((Inp.Position.X-SVBox.AbsolutePosition.X)/SVBox.AbsoluteSize.X,0,1)
   local Y=math.clamp((Inp.Position.Y-SVBox.AbsolutePosition.Y)/SVBox.AbsoluteSize.Y,0,1)
   Picker:_SetHSV(Picker._H,X,1-Y,Picker.Transparency)
  elseif Lib._ColorDrag=="Hue"then
   local X=math.clamp((Inp.Position.X-HueBar.AbsolutePosition.X)/HueBar.AbsoluteSize.X,0,1)
   Picker:_SetHSV(X,Picker._S,Picker._V,Picker.Transparency)
  elseif Lib._ColorDrag=="Alpha"then
   local X=math.clamp((Inp.Position.X-AlphaBar.AbsolutePosition.X)/AlphaBar.AbsoluteSize.X,0,1)
   Picker:_SetHSV(Picker._H,Picker._S,Picker._V,1-X)
  end
 end
 PopupDrag(SVBox,"SV")
 PopupDrag(HueBar,"Hue")
 PopupDrag(AlphaBar,"Alpha")
 local function RGBChanged()
  local Picker=Lib._ColorPopupPicker
  if not Picker then return end
  local R=math.clamp(tonumber(RBox.Text)or 0,0,255)
  local G=math.clamp(tonumber(GBox.Text)or 0,0,255)
  local B=math.clamp(tonumber(BBox.Text)or 0,0,255)
  Picker:SetValueRGB(RGB(R,G,B),Picker.Transparency)
 end
 RBox.FocusLost:Connect(RGBChanged)
 GBox.FocusLost:Connect(RGBChanged)
 BBox.FocusLost:Connect(RGBChanged)
 HexBox.FocusLost:Connect(function()
  local Picker=Lib._ColorPopupPicker
  local Color=HexColor(HexBox.Text)
  if Picker and Color then Picker:SetValueRGB(Color,Picker.Transparency)end
 end)

 function Win:CreateTab(Name,Icon)
  local TabBtn=Mk("TextButton",{Size=UDim2.new(0,52,0,42),Text="",AutoButtonColor=false,BorderSizePixel=0,LayoutOrder=#Win.Tabs+1,ClipsDescendants=true},TabList)
  Corn(TabBtn,10)
  FrameTheme(TabBtn,"Frame")
  local TabStroke=WhiteStroke(TabBtn,1,0)
  local IconId=GetIcon(Icon or Name)
  local IconObj=nil
  if IconId then
   IconObj=Mk("ImageLabel",{Size=UDim2.new(0,24,0,24),AnchorPoint=Vector2.new(.5,.5),Position=UDim2.new(.5,0,.5,0),BackgroundTransparency=1,Image=IconId},TabBtn)
   ThemeReg(IconObj,"Stroke","ImageColor3")
  else
   IconObj=Lbl(TabBtn,tostring(Name):sub(1,1):upper(),UDim2.new(1,0,1,0),UDim2.new(0,0,0,0),16,true,Enum.TextXAlignment.Center)
  end
  local Page=Mk("ScrollingFrame",{Size=UDim2.new(1,0,1,0),BorderSizePixel=0,BackgroundTransparency=1,ScrollBarThickness=4,ScrollBarImageTransparency=.35,CanvasSize=UDim2.new(0,0,0,0),Visible=false,ClipsDescendants=true},Holder)
  ThemeReg(Page,"Stroke","ScrollBarImageColor3")
  Mk("UIPadding",{PaddingTop=UDim.new(0,4),PaddingBottom=UDim.new(0,4),PaddingLeft=UDim.new(0,4),PaddingRight=UDim.new(0,4)},Page)
  local PageLayout=Mk("UIListLayout",{Padding=UDim.new(0,8),SortOrder=Enum.SortOrder.LayoutOrder,HorizontalAlignment=Enum.HorizontalAlignment.Center},Page)
  local Tab={Name=Name,_IsTab=true,_Page=Page,_Layout=PageLayout,_Btn=TabBtn}
  PageLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
   Page.CanvasSize=UDim2.new(0,0,0,PageLayout.AbsoluteContentSize.Y+8)
   if Win._Active==Tab then UpdateWindowHeight()end
  end)
  local Elements=MakeElements(Page,UpdateWindowHeight,nil)
  for K,V in pairs(Elements)do Tab[K]=V end
  Tab._IsTab=true
  Tab._Page=Page
  Tab._Layout=PageLayout
  local function Select()
   for _,Other in ipairs(Win.Tabs)do
    Other._Page.Visible=false
    FrameTheme(Other._Btn,"Frame")
    Other._Stroke.Thickness=1
   end
   Page.Visible=true
   Win._Active=Tab
   ThemeReg(TabBtn,"Accent","BackgroundColor3")
   TabStroke.Thickness=2
   UpdateWindowHeight()
   if TabList.AbsoluteSize.X>0 then
    local Scale=TabScale()
    local ContentX=(TabBtn.AbsolutePosition.X-TabList.AbsolutePosition.X)/Scale+TabList.CanvasPosition.X
    local WindowW=TabList.AbsoluteSize.X/Scale
    local Target=TabList.CanvasPosition.X
    if ContentX<Target+4 then
     Target=ContentX-4
    elseif ContentX+52>Target+WindowW-4 then
     Target=ContentX+52-WindowW+4
    end
    TabList.CanvasPosition=Vector2.new(math.clamp(Target,0,TabMaxScroll()),0)
   end
  end
  Tab.Select=Select
  Tab._Stroke=TabStroke
  TabBtn.MouseButton1Click:Connect(function()
   if Lib._TabDragMoved then return end
   Select()
  end)
  TabBtn.MouseEnter:Connect(function()
   TooltipLbl.Text=Name
   Tooltip.Visible=true
  end)
  TabBtn.MouseLeave:Connect(function()Tooltip.Visible=false end)
  table.insert(Win.Tabs,Tab)
  Win.Tabs[Name]=Tab
  if Win.First then
   Win.First=false
   Select()
  end
  return Tab
 end
 Win.AddTab=Win.CreateTab
 function Win:Destroy()
  Lib:Unload()
 end
 if LoadOn then
  task.spawn(function()
   local function Alive()return ScrGui.Parent and Main.Parent and LoadFrame.Parent end
   task.wait(.15)
   if not Alive()then return end
   for _,L in ipairs({LoadTitle,LoadSub,LoadDots})do
    TweenSvc:Create(L,TweenInfo.new(.45,Enum.EasingStyle.Exponential),{TextTransparency=0,TextStrokeTransparency=0}):Play()
    task.wait(.06)
   end
   local Start=tick()
   while Alive()and tick()-Start<LoadDur do
    local Count=math.floor((tick()-Start)*3)%3+1
    LoadDots.Text=string.rep(".",Count)
    task.wait(.08)
   end
   if not Alive()then return end
   for _,L in ipairs({LoadTitle,LoadSub,LoadDots})do
    TweenSvc:Create(L,TweenInfo.new(.25),{TextTransparency=1,TextStrokeTransparency=1}):Play()
   end
   task.wait(.28)
   if not Alive()then return end
   LoadFrame.Visible=false
   TitleBar.Visible=true
   Holder.Visible=true
   TabBar.Visible=true
   IsLoading=false
   local Target=380
   if AutoSize and Win._Active then
    Target=math.clamp(Win._Active._Layout.AbsoluteContentSize.Y+138,230,380)
   end
   TweenSvc:Create(Main,TweenInfo.new(.55,Enum.EasingStyle.Exponential,Enum.EasingDirection.Out),{Size=UDim2.new(0,520,0,Target)}):Play()
   TweenSvc:Create(LoadCover,TweenInfo.new(.55,Enum.EasingStyle.Exponential,Enum.EasingDirection.Out),{BackgroundTransparency=1}):Play()
   task.wait(.58)
   if Alive()then LoadCover.Visible=false end
  end)
 else
  task.defer(function()
   TweenSvc:Create(Scl,TweenInfo.new(.25,Enum.EasingStyle.Back,Enum.EasingDirection.Out),{Scale=BaseScale}):Play()
   task.delay(.26,function()AnimFactor=1 ApplyScale()end)
  end)
 end
 return Win
end

function Lib:Notify(Opts)
 Opts=Opts or{}
 local ScrGui=GuiPar:FindFirstChild("CheapUI")
 if not ScrGui then return end
 local Existing=0
 for _,Child in ipairs(ScrGui:GetChildren())do
  if Child.Name=="CheapNotify"then Existing+=1 end
 end
 local Card=Mk("Frame",{Name="CheapNotify",Size=UDim2.new(0,280,0,64),AnchorPoint=Vector2.new(1,1),Position=UDim2.new(1,20,1,-16-Existing*72),BorderSizePixel=0,ClipsDescendants=true,ZIndex=90},ScrGui)
 Corn(Card,12)
 FrameTheme(Card,"Background")
 GradientStroke(Card,1.5)
 local Title=Lbl(Card,Opts.Title or"Notification",UDim2.new(1,-24,0,22),UDim2.new(0,12,0,8),14)
 Title.ZIndex=91
 local Content=Lbl(Card,Opts.Content or"",UDim2.new(1,-24,0,26),UDim2.new(0,12,0,30),12,false)
 Content.ZIndex=91
 Content.TextWrapped=true
 Content.TextTruncate=Enum.TextTruncate.None
 TweenSvc:Create(Card,TweenInfo.new(.3,Enum.EasingStyle.Back,Enum.EasingDirection.Out),{Position=UDim2.new(1,-16,1,-16-Existing*72)}):Play()
 task.delay(Opts.Duration or 3,function()
  if Card.Parent then
   local Tween=TweenSvc:Create(Card,TweenInfo.new(.25,Enum.EasingStyle.Quad,Enum.EasingDirection.In),{Position=UDim2.new(1,20,1,-16-Existing*72)})
   Tween:Play()
   Tween.Completed:Connect(function()Card:Destroy()end)
  end
 end)
 return Card
end
function Lib:OnUnload(Fn)
 table.insert(Lib._UnloadFuncs,Fn)
end
function Lib:Unload()
 if Lib.Unloaded then return end
 Lib.Unloaded=true
 for _,Fn in ipairs(Lib._UnloadFuncs)do pcall(Fn)end
 for _,C in ipairs(Lib._WindowConns)do pcall(function()C:Disconnect()end)end
 Lib._WindowConns={}
 local ScrGui=GuiPar:FindFirstChild("CheapUI")
 if ScrGui then ScrGui:Destroy()end
end
Lib.Destroy=Lib.Unload

return Lib
