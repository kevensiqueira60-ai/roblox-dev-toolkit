-- Roblox Dev Toolkit v0.5.2 | MIT
local Selection = game:GetService('Selection')
local History = game:GetService('ChangeHistoryService')
local Run = game:GetService('RunService')
local Storage = game:GetService('ServerStorage')
local toolbar = plugin:CreateToolbar('Dev Toolkit')
local toggle = toolbar:CreateButton('Toolkit', 'Open Dev Toolkit', '')
local widget = plugin:CreateDockWidgetPluginGui('DevToolkit_v52', DockWidgetPluginGuiInfo.new(Enum.InitialDockState.Right,false,false,360,650,280,320))
widget.Title = 'Roblox Dev Toolkit'
local bg, card, ink, accent = Color3.fromRGB(19,24,33), Color3.fromRGB(37,48,65), Color3.fromRGB(235,241,250), Color3.fromRGB(37,112,100)
local root = Instance.new('ScrollingFrame',widget)
root.Size=UDim2.fromScale(1,1); root.BackgroundColor3=bg; root.BorderSizePixel=0; root.AutomaticCanvasSize=Enum.AutomaticSize.Y; root.CanvasSize=UDim2.new(); root.ScrollBarThickness=5
local pad=Instance.new('UIPadding',root); pad.PaddingTop=UDim.new(0,12); pad.PaddingBottom=UDim.new(0,12); pad.PaddingLeft=UDim.new(0,12); pad.PaddingRight=UDim.new(0,12)
local layout=Instance.new('UIListLayout',root); layout.SortOrder=Enum.SortOrder.LayoutOrder; layout.Padding=UDim.new(0,8)
local order=0
local group='General'
local groups={}
local function showGroup(name)
 for obj,g in pairs(groups) do obj.Visible=(g==name or g=='General') end
end
local translations={}
local pt=true
local function corner(x) Instance.new('UICorner',x).CornerRadius=UDim.new(0,8) end
local function row(class,en,br,height)
 local x=Instance.new(class); order+=1; x.LayoutOrder=order; x.Size=UDim2.new(1,-6,0,height); x.BackgroundColor3=card; x.BorderSizePixel=0; x.TextColor3=ink; x.Font=Enum.Font.GothamMedium; x.TextSize=14; x.TextWrapped=true; x.Text=pt and br or en; x.Parent=root; groups[x]=group; corner(x); table.insert(translations,{x,en,br}); return x
end
local function heading(en,br) local x=row('TextLabel',en,br,28); x.BackgroundTransparency=1; x.TextXAlignment=Enum.TextXAlignment.Left; return x end
local title=heading('DEV TOOLKIT • 0.5.2','DEV TOOLKIT • 0.5.2'); title.TextSize=19
local status=row('TextLabel','Ready','Pronto',72); status.TextSize=13
local function action(en,br,fn)
 local b=row('TextButton',en,br,42)
 b.Activated:Connect(function() local ok,msg=pcall(fn); status.Text=ok and tostring(msg or 'OK') or ('Error / Erro: '..tostring(msg)); status.TextColor3=ok and ink or Color3.fromRGB(255,160,150) end)
 return b
end
action('Language: English / Português','Idioma: Português / English',function() pt=not pt; for _,v in translations do v[1].Text=pt and v[3] or v[2] end; return pt and 'Pronto' or 'Ready' end)
local function edit(name,fn)
 assert(not Run:IsRunning(),'Stop the play test first / Pare o teste')
 local id=History:TryBeginRecording(name); assert(id,'Another edit is active')
 local ok,result=pcall(fn); History:FinishRecording(id,ok and Enum.FinishRecordingOperation.Commit or Enum.FinishRecordingOperation.Cancel); if not ok then error(result) end; return result
end
local function input(en,br,value)
 heading(en,br); local x=row('TextBox',value,value,34); x.ClearTextOnFocus=false; table.remove(translations); return x
end
for _,tab in {{'World','Mundo'},{'UI','Interfaces'},{'Tools','Ferramentas'}} do
 action(tab[1],tab[2],function() showGroup(tab[1]); root.CanvasPosition=Vector2.zero; return tab[2] end)
end
group='World'
heading('01 / WORLD','01 / MUNDO')
local size=input('Terrain width (32–256)','Largura do terreno (32–256)','64')
local count=input('Vegetation count (1–100)','Quantidade de plantas (1–100)','16')
local seed=input('Random seed','Semente aleatória','42')
local function number(box,min,max) local n=tonumber(box.Text); assert(n and n==n and n>=min and n<=max,'Invalid number / Número inválido'); return math.floor(n) end
local function part(parent,name,sz,pos,color,material,shape)
 local p=Instance.new('Part'); p.Name=name; p.Size=sz; p.Position=pos; p.Color=color; p.Anchored=true; p.Material=material or Enum.Material.SmoothPlastic; if shape then p.Shape=shape end; p.Parent=parent; return p
end
local themes={Forest={Color3.fromRGB(83,139,66),Enum.Material.Grass},Desert={Color3.fromRGB(222,188,124),Enum.Material.Sand},Snow={Color3.fromRGB(230,240,249),Enum.Material.Snow}}
local function biome(name)
 local w,n,s=number(size,32,256),number(count,1,100),number(seed,-1000000,1000000)
 return edit('Generate '..name,function()
 local selected=Selection:Get()[1]; local o=Vector3.new(0,0,0); if selected and selected:IsA('BasePart') then o=selected.Position+Vector3.new(0,selected.Size.Y/2,0) end
 local m=Instance.new('Model'); m.Name='Toolkit'..name; m.Parent=workspace
 if not selected or not selected:IsA('BasePart') then local hit=workspace:Raycast(Vector3.new(0,1000,0),Vector3.new(0,-2000,0)); if hit then o=hit.Position end end
 o+=Vector3.new(0,2,0)
 local rng=Random.new(s); local theme=themes[name]; part(m,'Ground',Vector3.new(w,2,w),o-Vector3.new(0,1,0),theme[1],theme[2])
 local grid=math.ceil(math.sqrt(n)); local step=(w-8)/grid
 assert(step>=4,"Reduce vegetation or increase terrain / Reduza plantas ou aumente terreno")
 for i=1,n do
 local col=(i-1)%grid; local line=math.floor((i-1)/grid); local p=o+Vector3.new(-w/2+4+(col+.5)*step+rng:NextNumber(-.2,.2)*step,0,-w/2+4+(line+.5)*step+rng:NextNumber(-.2,.2)*step); local h=rng:NextNumber(4,8)*math.min(1,step/12)
 local plant=Instance.new('Model'); plant.Name=name=='Desert' and 'Cactus' or 'Tree'; plant.Parent=m
 local function piece(label,sz,offset,col,mat,shape)
  return part(plant,label,sz,p+offset,col,mat,shape)
 end
 local function branch(a,b,width,col)
  local v=b-a; local q=piece('Branch',Vector3.new(width,v.Magnitude,width),(a+b)/2,col,Enum.Material.Wood)
  q.CFrame=CFrame.lookAt(p+(a+b)/2,p+b)*CFrame.Angles(math.pi/2,0,0)
 end
 local bark=Color3.fromRGB(102,72,49)
 if name=='Desert' then
  local green=Color3.fromRGB(68,132,88)
  piece('Stem',Vector3.new(1.4,h,1.4),Vector3.new(0,h/2,0),green)
  piece('Rounded tip',Vector3.new(1.4,1.4,1.4),Vector3.new(0,h,0),green,nil,Enum.PartType.Ball)
  for side=-1,1,2 do
   local y=h*(side==1 and .65 or .42)
   piece('Arm',Vector3.new(2,.8,.8),Vector3.new(side*1.1,y,0),green)
   piece('Arm tip',Vector3.new(.8,2,.8),Vector3.new(side*2,y+.6,0),green)
  end
 else
  local snow=name=='Snow'; local green=Color3.fromRGB(45+rng:NextInteger(0,25),100+rng:NextInteger(0,40),55+rng:NextInteger(0,20))
  piece('Trunk',Vector3.new(1.1,h,1.1),Vector3.new(0,h/2,0),bark,Enum.Material.Wood)
  if snow then
   for j=1,4 do
    local d=(5.8-j*.95)*h/6; local y=h*.45+j*h*.18
    local q=piece('Pine tier',Vector3.new(d,2.4,d),Vector3.new(0,y,0),green,nil,Enum.PartType.Ball)
    piece('Snow layer',Vector3.new(d*.85,.65,d*.85),Vector3.new(0,y+.85,0),theme[1],theme[2],Enum.PartType.Ball)
   end
  else
   for j=1,4 do
    local angle=j*math.pi/2+rng:NextNumber(-.4,.4); local tip=Vector3.new(math.cos(angle)*h*.25,h*.85+rng:NextNumber(-.5,.5),math.sin(angle)*h*.25)
    branch(Vector3.new(0,h*.55,0),tip,.45,bark)
    local d=h*rng:NextNumber(.55,.8)
    piece('Crown',Vector3.new(d,d*.85,d),tip,green,nil,Enum.PartType.Ball)
   end
   piece('Top crown',Vector3.new(h*.7,h*.65,h*.7),Vector3.new(0,h*1.12,0),green:Lerp(Color3.new(1,1,1),.12),nil,Enum.PartType.Ball)
  end
 end
 for j=1,2 do
  local offset=Vector3.new(rng:NextNumber(-step*.3,step*.3),.35,rng:NextNumber(-step*.3,step*.3))
  local d=rng:NextNumber(.7,1.6)
  local rock=piece('Stone',Vector3.new(d,.7,d*.8),offset,Color3.fromRGB(112,119,121),Enum.Material.Slate,Enum.PartType.Ball); rock.Orientation=Vector3.new(0,rng:NextInteger(0,180),15)
  if name=='Forest' then piece('Understory',Vector3.new(1.6,.9,1.4),-offset+Vector3.new(0,.8,0),Color3.fromRGB(74,145,66),nil,Enum.PartType.Ball) end
 end
 end
 Selection:Set({m}); return name..': '..n..' plants / plantas'
 end)
end
action('Generate forest','Gerar floresta',function() return biome('Forest') end)
action('Generate desert','Gerar deserto',function() return biome('Desert') end)
action('Generate snow','Gerar neve',function() return biome('Snow') end)
group='UI'
heading('02 / INTERFACES','02 / INTERFACES')
local menuTitle=input('Menu title','Título do menu','Minha loja')
local color=input('Accent color (hex)','Cor de destaque (hex)','38BDA9')
local width=input('Width (% of screen)','Largura (% da tela)','75')
local mode='Shop'
local refresh=function() end
local pendingPreset=nil
local entries={}
local editor=Instance.new('Frame',root); order+=1; editor.LayoutOrder=order; editor.Size=UDim2.new(1,-6,0,0); editor.AutomaticSize=Enum.AutomaticSize.Y; editor.BackgroundTransparency=1; groups[editor]=group
local el=Instance.new('UIListLayout',editor); el.SortOrder=Enum.SortOrder.LayoutOrder; el.Padding=UDim.new(0,8)
local function field(parent,class,value,y,h)
 local x=Instance.new(class,parent); x.Position=UDim2.new(0,8,0,y); x.Size=UDim2.new(1,-16,0,h); x.BackgroundColor3=bg; x.TextColor3=ink; x.Font=Enum.Font.GothamMedium; x.TextSize=13; x.TextWrapped=true; x.Text=value; corner(x); return x
end
local function addItem(name,price,image)
 assert(#entries<50,'Maximum 50 items / Máximo 50 itens')
 local f=Instance.new('Frame',editor); f.LayoutOrder=#entries+1; f.Size=UDim2.new(1,0,0,156); f.BackgroundColor3=card; corner(f)
 local n=field(f,'TextBox',name,8,32); n.PlaceholderText='Nome / Name'; n.ClearTextOnFocus=false
 local p=field(f,'TextBox',price,44,32); p.PlaceholderText='Preço / Price'; p.ClearTextOnFocus=false
 local im=field(f,'TextBox',image,80,32); im.PlaceholderText='Image asset ID (optional)'; im.ClearTextOnFocus=false
 local remove=field(f,'TextButton','− Remover / Remove',116,32)
 local entry={frame=f,name=n,price=p,image=im}; table.insert(entries,entry)
 for _,box in {n,p,im} do box.FocusLost:Connect(function() refresh() end) end
 remove.Activated:Connect(function() local i=table.find(entries,entry); if i then table.remove(entries,i); f:Destroy(); refresh() end end)
end
local function preset(kind,titleText,names)
 mode=kind; menuTitle.Text=titleText
 for _,e in entries do e.frame:Destroy() end; table.clear(entries)
 for _,n in names do addItem(n,kind=='Shop' and '100' or '', '') end
end
local function choosePreset(kind,titleText,names)
 if #entries>0 and pendingPreset~=kind then pendingPreset=kind; return 'Click same preset again to replace items / Clique novamente para substituir itens' end
 pendingPreset=nil; preset(kind,titleText,names); refresh(); return 'Preset applied / Modelo aplicado'
end
action('Shop preset','Modelo de loja',function() return choosePreset('Shop','Minha loja',{'Item 1','Item 2','Item 3'}) end)
action('Inventory preset','Modelo de inventário',function() return choosePreset('Inventory','Inventário',{'Item 1','Item 2'}) end)
action('Main menu preset','Modelo de menu',function() return choosePreset('Menu','Menu',{'Jogar','Configurações','Créditos'}) end)
action('+ Add item / button','+ Adicionar item / botão',function() addItem('Item '..(#entries+1),mode=='Shop' and '100' or '',''); refresh(); return #entries..' items' end)
preset('Shop','Minha loja',{'Item 1','Item 2','Item 3'})
local previewWindow=plugin:CreateDockWidgetPluginGui('DevToolkitPreview52',DockWidgetPluginGuiInfo.new(Enum.InitialDockState.Right,false,true,480,540,280,320)); previewWindow.Title='Toolkit • Preview / Prévia'
local preview=Instance.new('Frame',previewWindow); preview.Size=UDim2.fromScale(1,1); preview.BackgroundColor3=bg; corner(preview)
local function config()
 assert(#entries>0,'Add at least one item / Adicione um item')
 assert(menuTitle.Text:match('%S'),'Title required / Título obrigatório')
 local data={}; for _,e in entries do
  if mode=='Shop' then local price=tonumber(e.price.Text); assert(price and price>=0 and price<=1000000000 and price%1==0,'Invalid price / Preço inválido') end
  local id=e.image.Text:match('^%s*(%d+)%s*$'); assert(e.image.Text=='' or id,'Image must be a numeric asset ID')
  assert(e.name.Text:match('%S'),'Item name required'); table.insert(data,{name=e.name.Text,price=e.price.Text,image=id})
 end
 local hex=color.Text:gsub('#',''); assert(#hex==6 and hex:match('^%x+$'),'Invalid hex / Cor inválida')
 return data,Color3.fromHex(hex),number(width,30,90)/100
end
local function build(parent,data,tint,w,isPreview)
 local f=Instance.new('Frame',parent); f.Name='Panel'; f.AnchorPoint=Vector2.new(.5,.5); f.Position=UDim2.fromScale(.5,.5); f.Size=UDim2.fromScale(w,.85); f.BackgroundColor3=bg; corner(f)
 local limit=Instance.new('UISizeConstraint',f); limit.MaxSize=Vector2.new(820,650)
 local stroke=Instance.new('UIStroke',f); stroke.Color=tint; stroke.Thickness=2
 local function text(parent,class,name,value,pos,sz,col,max)
  local x=Instance.new(class,parent); x.Name=name; x.Text=value; x.Position=pos; x.Size=sz; x.TextColor3=ink; x.TextScaled=true; x.TextWrapped=true; x.BorderSizePixel=0; x.BackgroundColor3=col; x.Font=Enum.Font.GothamMedium; corner(x); local cap=Instance.new('UITextSizeConstraint',x); cap.MaxTextSize=max or 16; return x
 end
 text(f,'TextLabel','Title',menuTitle.Text,UDim2.fromScale(.04,.03),UDim2.fromScale(.76,.12),bg,24)
 local close=text(f,'TextButton','Close','×',UDim2.fromScale(.84,.03),UDim2.fromScale(.12,.12),card,24)
 local info=text(f,'TextLabel','Status','',UDim2.fromScale(.04,.89),UDim2.fromScale(.92,.08),bg)
 local scroll=Instance.new('ScrollingFrame',f); scroll.Name='Items'; scroll.Position=UDim2.fromScale(.04,.18); scroll.Size=UDim2.fromScale(.92,.69); scroll.BackgroundTransparency=1; scroll.BorderSizePixel=0; scroll.CanvasSize=UDim2.new(); scroll.AutomaticCanvasSize=Enum.AutomaticSize.Y; scroll.ScrollBarThickness=5
 local grid=Instance.new('UIGridLayout',scroll); grid.SortOrder=Enum.SortOrder.LayoutOrder; grid.CellPadding=UDim2.fromOffset(8,8); local function resizeGrid() local columns=(mode=='Menu' or scroll.AbsoluteSize.X<300) and 1 or 2; grid.CellSize=UDim2.new(1/columns,-10,0,mode=='Menu' and 54 or 154) end; scroll:GetPropertyChangedSignal('AbsoluteSize'):Connect(resizeGrid); resizeGrid()
 for i,v in data do
  local tile=Instance.new('Frame',scroll); tile.Name='Item'..i; tile.LayoutOrder=i; tile.BackgroundColor3=card; corner(tile)
  if mode~='Menu' then
   local icon=Instance.new('ImageLabel',tile); icon.BackgroundColor3=bg; icon.BorderSizePixel=0; icon.Position=UDim2.fromScale(.08,.05); icon.Size=UDim2.fromScale(.84,.43); icon.ScaleType=Enum.ScaleType.Fit; if v.image then icon.Image='rbxassetid://'..v.image else local placeholder=text(icon,'TextLabel','Placeholder',pt and 'Sem imagem' or 'No image',UDim2.fromScale(0,0),UDim2.fromScale(1,1),bg,12); placeholder.TextTransparency=.35 end; corner(icon)
   text(tile,'TextLabel','ItemName',v.name,UDim2.fromScale(.04,.5),UDim2.fromScale(.92,.19),card)
  end
  local caption=mode=='Shop' and ((pt and 'Comprar • ' or 'Buy • ')..v.price) or (mode=='Inventory' and (pt and 'Selecionar' or 'Select') or v.name)
  local btn=text(tile,'TextButton','Action',caption,UDim2.fromScale(.05,mode=='Menu' and .1 or .73),UDim2.fromScale(.9,mode=='Menu' and .8 or .23),tint); btn:SetAttribute('ItemName',v.name)
  if isPreview then btn.Activated:Connect(function() info.Text=v.name end) end
 end
 if isPreview then close.Activated:Connect(function() previewWindow.Enabled=false end) end
 return f
end
local function renderPreview()
 local data,tint,w=config(); preview:ClearAllChildren(); corner(preview); build(preview,data,tint,w,true); previewWindow.Enabled=true
end
refresh=function()
 if previewWindow.Enabled then local ok,msg=pcall(renderPreview); if not ok then previewWindow.Enabled=false; status.Text=tostring(msg) end end
end
for _,box in {menuTitle,color,width} do box.FocusLost:Connect(refresh) end
action('Preview in plugin','Prévia no plugin',function() renderPreview(); return 'Preview ready / Prévia pronta' end)
action('Close preview','Fechar prévia',function() previewWindow.Enabled=false end)
local function setGeneratedVisible(visible)
 return edit('Toggle generated UI',function()
 local n=0
 for _,gui in game:GetService('StarterGui'):GetChildren() do
 if gui:IsA('ScreenGui') and gui:GetAttribute('DevToolkitGenerated')==true then gui.Enabled=visible; n+=1 end
 end
 return tostring(n)..' interfaces / interfaces'
 end)
end
action('Hide generated menus in editor','Ocultar menus gerados no editor',function() return setGeneratedVisible(false) end)
action('Show generated menus','Mostrar menus gerados',function() return setGeneratedVisible(true) end)
local function template()
 local data,tint,w=config()
 return edit('Create custom UI',function()
  local starter=game:GetService('StarterGui'); local old=starter:FindFirstChild('Toolkit'..mode)
  assert(not old or old:GetAttribute('DevToolkitGenerated')==true,'Name already used / Nome já utilizado')
  local gui=Instance.new('ScreenGui'); gui.Name='Toolkit'..mode; gui.ResetOnSpawn=false; gui.Enabled=false; gui.DisplayOrder=20; gui:SetAttribute('DevToolkitGenerated',true)
  local f=build(gui,data,tint,w,false)
  local controller=Instance.new('LocalScript'); controller.Name='MenuController'; controller.Source=[=[
local panel=script.Parent
local gui=panel.Parent
gui.Enabled=true
local close=panel:WaitForChild('Close')
close.Activated:Connect(function() gui.Enabled=false end)
for _,tile in panel:WaitForChild('Items'):GetChildren() do
 local button=tile:FindFirstChild('Action')
 if button and button:IsA('TextButton') then
  button.Activated:Connect(function() panel.Status.Text=tostring(button:GetAttribute('ItemName')) end)
 end
end
]=]; controller.Parent=f; if old then old:Destroy() end; gui.Parent=starter; Selection:Set({gui}); return 'Created hidden / Criado oculto. Preview or Play to view.'
 end)
end
action('Generate interface','Gerar interface',template)
action('Close editor preview','Fechar prévia no editor',function() previewWindow.Enabled=false; return 'Preview closed / Prévia fechada' end)
group='Tools'
heading('03 / INSPECTION','03 / INSPEÇÃO')
local function parts() local seen,out={},{}; local function add(x) if x:IsA('BasePart') and not seen[x] then seen[x]=true; table.insert(out,x) end end; for _,x in Selection:Get() do add(x); for _,d in x:GetDescendants() do add(d) end end; return out end
action('Inspect selection','Inspecionar seleção',function() local p=parts(); local loose=0; for _,x in p do if not x.Anchored then loose+=1 end end; return string.format('%d parts / peças | %d unanchored / soltas',#p,loose) end)
action('Anchor selection','Ancorar seleção',function() return edit('Anchor',function() local p=parts(); assert(#p>0,'Select parts first'); for _,x in p do x.Anchored=true end; return #p..' anchored / ancoradas' end) end)
action('Script inventory','Inventário de scripts',function() local n,l,t,unread=0,0,0,0; for _,x in game:GetDescendants() do if x:IsA('LuaSourceContainer') then n+=1; local ok,s=pcall(function() return x.Source end); if ok then local _,a=s:gsub('\n',''); local _,b=s:gsub('TODO',''); l+=s=='' and 0 or a+1; t+=b else unread+=1 end end end; return string.format('%d scripts | %d lines / linhas | %d TODO | %d unread / ilegíveis',n,l,t,unread) end)
heading('04 / BACKUP','04 / CÓPIAS')
action('Snapshot selection','Copiar seleção',function() return edit('Snapshot',function() local sel=Selection:Get(); assert(#sel>0,'Select objects first'); local folder=Instance.new('Folder'); folder.Name='ToolkitSnapshot_'..os.time(); folder.Parent=Storage; local n=0; for _,x in sel do local nested=false; for _,y in sel do if x~=y and x:IsDescendantOf(y) then nested=true; break end end; if not nested and x.Archivable and x.Parent~=game then local c=x:Clone(); if c then c.Parent=folder; n+=1 end end end; if n==0 then folder:Destroy(); error('No cloneable objects') end; Selection:Set({folder}); return n..' copies / cópias in ServerStorage' end) end)
action('Restore selected snapshot to Workspace','Restaurar cópia selecionada no Workspace',function() return edit('Restore snapshot',function() local folder=Selection:Get()[1]; assert(folder and folder:IsA('Folder') and folder.Parent==Storage and folder.Name:match('^ToolkitSnapshot_'),'Select snapshot folder in ServerStorage'); assert(not folder:GetAttribute('ToolkitRestored'),'Already restored / Já restaurado'); local restored={}; for _,x in folder:GetChildren() do assert(not workspace:FindFirstChild(x.Name),'Object name already exists in Workspace / Nome já existe no Workspace') end; for _,x in folder:GetChildren() do local c=x:Clone(); if c then c.Parent=workspace; table.insert(restored,c) end end; folder:SetAttribute('ToolkitRestored',true); Selection:Set(restored); return #restored..' restored to Workspace' end) end)
heading('Ctrl+Z: undo edits','Ctrl+Z: desfazer alterações')
showGroup('UI')
toggle.Click:Connect(function() widget.Enabled=not widget.Enabled; if not widget.Enabled then previewWindow.Enabled=false end end)
