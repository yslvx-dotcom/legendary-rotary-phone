-- ===================== LOG DE EXECUÇÃO (WEBHOOK DO DISCORD) =====================
-- cole a URL do seu webhook entre as aspas; vazio = desligado
-- manda só: usuário, ID, jogo, executor e o resultado (entrou / barrado). Não coleta IP nem HWID.
local LOG_WEBHOOK="https://discord.com/api/webhooks/1583696152002429008/Fz8K0k3JuuqyQZ8hzma6dylHslKSaGF8zXnAzPQGXEth70XwBLEj2gEaMdlZZrc6uOvY"
local function angellLog(status)
	if LOG_WEBHOOK=="" then return end
	task.spawn(function()
		pcall(function()
			local send=nil
			pcall(function() send=request or http_request or (syn and syn.request) or (http and http.request) or (fluxus and fluxus.request) end)
			if type(send)~="function" then return end
			local me=game:GetService("Players").LocalPlayer
			if not me then return end
			local executor="?"
			pcall(function() if identifyexecutor then executor=tostring((identifyexecutor())) end end)
			local gameName="?"
			pcall(function() gameName=tostring(game:GetService("MarketplaceService"):GetProductInfo(game.PlaceId).Name) end)
			local denied=string.sub(status,1,6)=="barrad"
			local body=game:GetService("HttpService"):JSONEncode({
				username="Angell log",
				allowed_mentions={parse={}},
				embeds={{
					title="Execução: "..status,
					color=denied and 15548997 or 5763719,
					fields={
						{name="Usuário",value=me.Name.." ("..me.DisplayName..")",inline=true},
						{name="UserId",value=tostring(me.UserId),inline=true},
						{name="Executor",value=executor,inline=true},
						{name="Jogo",value=gameName.." ("..tostring(game.PlaceId)..")",inline=false},
					},
					timestamp=os.date("!%Y-%m-%dT%H:%M:%SZ"),
				}},
			})
			send({Url=LOG_WEBHOOK,Method="POST",Headers={["Content-Type"]="application/json"},Body=body})
		end)
	end)
end

-- ===================== WHITELIST =====================
-- só esses usuários (nome de usuário do Roblox, sem diferenciar maiúsculas) conseguem rodar o painel
do
	local WHITELIST={"pcxzsv","0512yago11","pexe_frit0nhewzadinh","floparrumaticu","salva_cururu"}
	local Players=game:GetService("Players")
	local me=Players.LocalPlayer
	if not me then
		Players:GetPropertyChangedSignal("LocalPlayer"):Wait()
		me=Players.LocalPlayer
	end
	local allowed=false
	for _,name in ipairs(WHITELIST) do
		if me and string.lower(me.Name)==name then allowed=true break end
	end
	if not allowed then
		warn("[Angell] acesso negado: este painel é privado.")
		angellLog("barrado (fora da whitelist)")
		return
	end
end

-- ===================== SENHA =====================
-- pcxzsv e 0512yago11 entram direto; quem mais estiver na whitelist ainda precisa digitar a senha (guardada só como hash, não em texto)
do
	local lp=game:GetService("Players").LocalPlayer
	local lname=lp and string.lower(lp.Name) or ""
	if lname~="pcxzsv" and lname~="0512yago11" then
	local PASSWORD_HASH="a363cfa5-a99c5d6c" -- hash da senha em minúsculas (a checagem ignora maiúsculas/minúsculas, espaços e caracteres invisíveis)
	local MAX_TRIES=3
	local HEX="0123456789abcdef"
	local function hex8(n)
		local out={}
		for i=8,1,-1 do
			local digit=n%16
			out[i]=string.sub(HEX,digit+1,digit+1)
			n=(n-digit)/16
		end
		return table.concat(out)
	end
	local function cleanInput(text)
		-- tira espaços, quebras de linha, caracteres invisíveis/acentuados que alguns teclados/executores colocam; ignora maiúsculas
		return string.lower((string.gsub(tostring(text),"[%s%c\128-\255]","")))
	end
	local function hashPassword(text)
		local a,b=5381,52711
		for i=1,#text do
			local byte=string.byte(text,i)
			a=(a*33+byte)%4294967291
			b=(b*131+byte+i)%4294967279
		end
		return hex8(a).."-"..hex8(b)
	end

	local Players=game:GetService("Players")
	local me=Players.LocalPlayer
	local playerGui=me:WaitForChild("PlayerGui",15)
	if not playerGui then warn("[Angell] PlayerGui não encontrado") return end
	local oldGate=playerGui:FindFirstChild("AngellGate")
	if oldGate then oldGate:Destroy() end

	local function make(class,props,children)
		local object=Instance.new(class)
		for key,value in pairs(props) do object[key]=value end
		for _,child in ipairs(children or {}) do child.Parent=object end
		return object
	end
	local INK=Color3.fromRGB(52,62,112)
	local INK_SOFT=Color3.fromRGB(116,126,174)
	local ACCENT=Color3.fromRGB(139,128,255)

	local gui=make("ScreenGui",{Name="AngellGate",ResetOnSpawn=false,IgnoreGuiInset=true,DisplayOrder=1000})
	local card=make("Frame",{
		Size=UDim2.fromOffset(270,168),AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromScale(0.5,0.5),
		BackgroundColor3=Color3.fromRGB(244,242,255),BorderSizePixel=0,Parent=gui,
	},{
		make("UICorner",{CornerRadius=UDim.new(0,20)}),
		make("UIStroke",{Color=ACCENT,Thickness=2}),
	})
	make("TextLabel",{
		Size=UDim2.new(1,0,0,34),Position=UDim2.fromOffset(0,10),BackgroundTransparency=1,Text="✦ Angell ✦",
		Font=Enum.Font.FredokaOne,TextSize=22,TextColor3=INK,Parent=card,
	})
	make("TextLabel",{
		Size=UDim2.new(1,0,0,16),Position=UDim2.fromOffset(0,42),BackgroundTransparency=1,Text="digite a senha pra entrar",
		Font=Enum.Font.GothamMedium,TextSize=12,TextColor3=INK_SOFT,Parent=card,
	})
	local boxFrame=make("Frame",{
		Size=UDim2.new(1,-40,0,36),Position=UDim2.fromOffset(20,66),BackgroundColor3=Color3.new(1,1,1),BorderSizePixel=0,Parent=card,
	},{
		make("UICorner",{CornerRadius=UDim.new(1,0)}),
		make("UIStroke",{Color=Color3.fromRGB(205,200,255),Thickness=1.5}),
	})
	local box=make("TextBox",{
		Size=UDim2.new(1,-24,1,0),Position=UDim2.fromOffset(12,0),BackgroundTransparency=1,Text="",ClearTextOnFocus=false,
		TextTransparency=1,Font=Enum.Font.GothamMedium,TextSize=14,TextColor3=INK,TextXAlignment=Enum.TextXAlignment.Left,Parent=boxFrame,
	})
	local mask=make("TextLabel",{
		Size=UDim2.new(1,-24,1,0),Position=UDim2.fromOffset(12,0),BackgroundTransparency=1,Text="senha",
		Font=Enum.Font.GothamMedium,TextSize=14,TextColor3=INK_SOFT,TextXAlignment=Enum.TextXAlignment.Left,Active=false,Parent=boxFrame,
	})
	box:GetPropertyChangedSignal("Text"):Connect(function()
		if #box.Text==0 then
			mask.Text="senha"
			mask.TextColor3=INK_SOFT
		else
			mask.Text=string.rep("•",#box.Text)
			mask.TextColor3=INK
		end
	end)
	local message=make("TextLabel",{
		Size=UDim2.new(1,-40,0,16),Position=UDim2.fromOffset(20,106),BackgroundTransparency=1,Text="",
		Font=Enum.Font.GothamMedium,TextSize=12,TextColor3=Color3.fromRGB(220,70,100),Parent=card,
	})
	local enter=make("TextButton",{
		Size=UDim2.new(1,-40,0,32),Position=UDim2.fromOffset(20,128),BackgroundColor3=ACCENT,Text="entrar",AutoButtonColor=true,
		Font=Enum.Font.FredokaOne,TextSize=15,TextColor3=Color3.new(1,1,1),BorderSizePixel=0,Parent=card,
	},{make("UICorner",{CornerRadius=UDim.new(1,0)})})
	gui.Parent=playerGui

	local result=nil
	local tries=0
	local function submit()
		if result~=nil then return end
		local typed=cleanInput(box.Text)
		local typedHash=hashPassword(typed)
		if typedHash==PASSWORD_HASH then
			result=true
		else
			warn("[Angell] senha não confere ("..#typed.." caractere(s) lido(s))")
			tries=tries+1
			box.Text=""
			if tries>=MAX_TRIES then
				result=false
			else
				message.Text="senha errada ("..tries.."/"..MAX_TRIES..")"
			end
		end
	end
	enter.MouseButton1Click:Connect(submit)
	box.FocusLost:Connect(function(enterPressed) if enterPressed then submit() end end)

	repeat task.wait(0.1) until result~=nil or not gui.Parent
	gui:Destroy()
	if result~=true then
		warn("[Angell] acesso negado: senha incorreta.")
		angellLog("barrado (senha errada)")
		return
	end
	end
end

-- ===================== ANTI-DUPLICATA =====================
local ENV=(getgenv and getgenv()) or shared

if ENV.AngellGunCustomizer then pcall(ENV.AngellGunCustomizer.Kill) ENV.AngellGunCustomizer=nil end -- versão antiga
if ENV.AngellPanel then pcall(ENV.AngellPanel.Kill) end
local SESSION={Alive=true,Connections={},Cleanup=nil}
function SESSION.Kill()
if not SESSION.Alive then return end
SESSION.Alive=false
for _,c in ipairs(SESSION.Connections) do c:Disconnect() end
SESSION.Connections={}
if SESSION.Cleanup then pcall(SESSION.Cleanup) end
end
ENV.AngellPanel=SESSION
local function track(c) table.insert(SESSION.Connections,c) return c end
local Players=game:GetService("Players")
local UserInputService=game:GetService("UserInputService")
local TweenService=game:GetService("TweenService")
local RunService=game:GetService("RunService")
local player=Players.LocalPlayer
local PlayerGui=player:WaitForChild("PlayerGui")
if not SESSION.Alive then return end
-- ===================== CELULAR OU PC =====================
;(function()
	local gui=Instance.new("ScreenGui")
	gui.Name="AngellDevice" gui.ResetOnSpawn=false gui.IgnoreGuiInset=true gui.DisplayOrder=1500
	local function make(class,props,parent)
		local o=Instance.new(class)
		for k,v in pairs(props) do o[k]=v end
		o.Parent=parent
		return o
	end
	local function round(o,r) make("UICorner",{CornerRadius=r},o) end
	local card=make("Frame",{Size=UDim2.fromOffset(260,130),AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromScale(0.5,0.5),BackgroundColor3=Color3.fromRGB(244,242,255),BorderSizePixel=0},gui)
	round(card,UDim.new(0,20))
	make("UIStroke",{Color=Color3.fromRGB(139,128,255),Thickness=2},card)
	make("TextLabel",{Size=UDim2.new(1,0,0,40),Position=UDim2.fromOffset(0,10),BackgroundTransparency=1,Text="você está no...",Font=Enum.Font.FredokaOne,TextSize=19,TextColor3=Color3.fromRGB(52,62,112)},card)
	local choice=nil
	local function option(text,x,mobile)
		local b=make("TextButton",{Size=UDim2.fromOffset(108,48),Position=UDim2.fromOffset(x,64),Text=text,Font=Enum.Font.FredokaOne,TextSize=17,TextColor3=Color3.new(1,1,1),BackgroundColor3=Color3.fromRGB(139,128,255),BorderSizePixel=0},card)
		round(b,UDim.new(1,0))
		b.MouseButton1Click:Connect(function() choice=mobile end)
	end
	option("📱 Celular",16,true)
	option("💻 PC",136,false)
	gui.Parent=PlayerGui
	repeat task.wait(0.1) until choice~=nil or not SESSION.Alive
	SESSION.Mobile=choice==true
	gui:Destroy()
end)()
if not SESSION.Alive then return end
-- ===================== TELA DE LOADING =====================
-- aparece assim que o acesso é liberado e some sozinha quando tudo (funções, UI e texturas) terminou de carregar
-- a barra anda conforme as etapas reais do carregamento; se algo travar ela fecha sozinha depois de um tempo
local boot=(function()
	local none={Set=function() end,Step=function() end,Finish=function() end}
	local gui=nil
	local built,api=pcall(function()
		local camera=workspace.CurrentCamera
		local viewport=camera and camera.ViewportSize or Vector2.new(1280,720)
		local W,H=math.max(viewport.X,320),math.max(viewport.Y,240)
		local function make(class,props,children)
			local object=Instance.new(class)
			for key,value in pairs(props) do
				if key~="Parent" then object[key]=value end
			end
			for _,child in ipairs(children or {}) do child.Parent=object end
			object.Parent=props.Parent
			return object
		end
		local PINK=Color3.fromRGB(255,184,188)
		local PINK_LIGHT=Color3.fromRGB(255,208,210)
		local CREAM=Color3.fromRGB(255,250,232)
		local STRIPE=Color3.fromRGB(255,176,184)
		local WHITE=Color3.fromRGB(255,255,255)
		local FACE=Color3.fromRGB(150,96,108)

		gui=make("ScreenGui",{Name="AngellLoading",ResetOnSpawn=false,IgnoreGuiInset=true,DisplayOrder=2000,ZIndexBehavior=Enum.ZIndexBehavior.Sibling})
		local root=make("Frame",{Name="Raiz",Size=UDim2.fromScale(1,1),BackgroundColor3=CREAM,BorderSizePixel=0,Active=true,ClipsDescendants=true,Parent=gui})

		-- xadrez de baixo (cada faixa é translúcida, onde se cruzam fica mais escuro)
		local cell=math.clamp(math.floor(W/24.5),28,96)
		local gingham=math.floor(H*0.6)
		for i=0,math.ceil(W/(cell*2)) do
			make("Frame",{Position=UDim2.fromOffset(i*cell*2,gingham),Size=UDim2.fromOffset(cell,H-gingham+cell),BackgroundColor3=STRIPE,BackgroundTransparency=0.55,BorderSizePixel=0,Parent=root})
		end
		for j=0,math.ceil((H-gingham)/(cell*2)) do
			make("Frame",{Position=UDim2.fromOffset(0,gingham+j*cell*2),Size=UDim2.new(1,0,0,cell),BackgroundColor3=STRIPE,BackgroundTransparency=0.55,BorderSizePixel=0,Parent=root})
		end

		-- "pingo" rosa com a borda ondulada (colunas finas seguindo uma onda), com uma faixa mais clara embaixo
		local columnWidth=math.clamp(math.floor(W/400),3,5)
		local base,amplitude=H*0.775,H*0.065
		local function waveY(x)
			local angle=x/W*2*math.pi
			return base+amplitude*(math.sin(angle*2.4+1)*0.75+math.sin(angle*4.6+1.7)*0.25)
		end
		local x=0
		while x<W do
			local edge=waveY(x+columnWidth/2)
			make("Frame",{Position=UDim2.fromOffset(x,0),Size=UDim2.fromOffset(columnWidth+1,edge+H*0.03),BackgroundColor3=PINK_LIGHT,BorderSizePixel=0,Parent=root})
			x=x+columnWidth
		end
		x=0
		while x<W do
			local edge=waveY(x+columnWidth/2)
			make("Frame",{Position=UDim2.fromOffset(x,0),Size=UDim2.fromOffset(columnWidth+1,edge),BackgroundColor3=PINK,BorderSizePixel=0,Parent=root})
			x=x+columnWidth
		end

		-- grupo do meio (desenhado em 280x118 e escalado pro tamanho da tela)
		local group=make("Frame",{Name="Grupo",AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromScale(0.5,0.46),Size=UDim2.fromOffset(280,118),BackgroundTransparency=1,Parent=root},{
			make("UIScale",{Scale=math.clamp(H/414,0.9,2.4)}),
		})
		make("TextLabel",{Size=UDim2.fromOffset(280,30),BackgroundTransparency=1,Text="loading",Font=Enum.Font.FredokaOne,TextSize=28,TextColor3=WHITE,Parent=group})
		make("Frame",{Name="Barra",Position=UDim2.fromOffset(10,38),Size=UDim2.fromOffset(260,46),BackgroundTransparency=1,BorderSizePixel=0,Parent=group},{
			make("UIStroke",{Color=WHITE,Thickness=3}),
		})
		local BAR_INNER=250
		local fill=make("Frame",{Name="Enchimento",Position=UDim2.fromOffset(15,43),Size=UDim2.fromOffset(0,36),BackgroundColor3=WHITE,BorderSizePixel=0,Parent=group})
		make("TextLabel",{Size=UDim2.fromOffset(280,22),Position=UDim2.fromOffset(0,94),BackgroundTransparency=1,Text="obrigada por ser um beta tester",Font=Enum.Font.FredokaOne,TextSize=15,TextColor3=WHITE,Parent=group})

		-- nuvenzinha na ponta da barra (contorno rosa por trás, nuvem branca na frente, rostinho)
		local cloud=make("Frame",{Name="Nuvem",AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromOffset(15,61),Size=UDim2.fromOffset(56,42),BackgroundTransparency=1,Parent=group})
		local function cloudLayer(grow,color)
			for _,bump in ipairs({{3,15,18},{10,5,20},{23,2,24},{35,11,18}}) do
				make("Frame",{Position=UDim2.fromOffset(bump[1]-grow,bump[2]-grow),Size=UDim2.fromOffset(bump[3]+grow*2,bump[3]+grow*2),BackgroundColor3=color,BorderSizePixel=0,Parent=cloud},{
					make("UICorner",{CornerRadius=UDim.new(1,0)}),
				})
			end
			make("Frame",{Position=UDim2.fromOffset(6-grow,19-grow),Size=UDim2.fromOffset(44+grow*2,18+grow*2),BackgroundColor3=color,BorderSizePixel=0,Parent=cloud},{
				make("UICorner",{CornerRadius=UDim.new(0,9+grow)}),
			})
		end
		cloudLayer(3,Color3.fromRGB(255,170,180))
		cloudLayer(0,WHITE)
		for _,eyeX in ipairs({21,33}) do
			make("Frame",{Position=UDim2.fromOffset(eyeX,22),Size=UDim2.fromOffset(3.4,3.4),BackgroundColor3=FACE,BorderSizePixel=0,Parent=cloud},{make("UICorner",{CornerRadius=UDim.new(1,0)})})
		end
		-- sorriso = metade de baixo de um círculo com contorno
		make("Frame",{Position=UDim2.fromOffset(24.4,26.4),Size=UDim2.fromOffset(7.2,3.8),BackgroundTransparency=1,ClipsDescendants=true,Parent=cloud},{
			make("Frame",{Position=UDim2.fromOffset(1.1,-2.5),Size=UDim2.fromOffset(5,5),BackgroundTransparency=1,BorderSizePixel=0},{
				make("UICorner",{CornerRadius=UDim.new(1,0)}),
				make("UIStroke",{Color=FACE,Thickness=1.2}),
			}),
		})

		local target,shown,clock=0.02,0,0
		local calm=0 -- segundos seguidos sem nenhum quadro lento
		local closing=false
		local connection
		local function destroy()
			if connection then connection:Disconnect() connection=nil end
			if gui then pcall(function() gui:Destroy() end) end
		end
		connection=RunService.RenderStepped:Connect(function(dt)
			if not SESSION.Alive then destroy() return end
			clock=clock+dt
			if dt>0.08 then calm=0 else calm=calm+dt end
			shown=shown+(target-shown)*(1-math.exp(-3.5*dt))
			if target-shown<0.0008 then shown=target end
			local pixels=shown*BAR_INNER
			fill.Size=UDim2.fromOffset(pixels,36)
			cloud.Position=UDim2.fromOffset(15+pixels,61+math.sin(clock*5)*1.6)
			cloud.Rotation=math.sin(clock*3.2)*5
		end)
		gui.Parent=PlayerGui
		task.delay(90,function() if gui and gui.Parent then destroy() end end) -- trava de segurança

		local controls={}
		function controls.Set(fraction)
			if fraction>target then target=math.min(fraction,1) end
		end
		-- sobe a barra e deixa passar um quadro pra tela aparecer/atualizar antes do próximo trecho pesado
		function controls.Step(fraction)
			controls.Set(fraction)
			if gui and gui.Parent then RunService.Heartbeat:Wait() end
		end
		function controls.Finish()
			if closing then return end
			closing=true
			target=1
			-- espera a barra encher (leva uns 2s, então a tela nunca pisca) e fecha
			local waitStart=os.clock()
			while gui and gui.Parent and shown<0.995 and os.clock()-waitStart<10 do RunService.Heartbeat:Wait() end
			-- só some depois que o jogo parou de engasgar: ~1s seguido sem quadro lento (no máximo 8s de espera)
			local calmStart=os.clock()
			calm=0
			while gui and gui.Parent and calm<1 and os.clock()-calmStart<8 do RunService.Heartbeat:Wait() end
			task.spawn(function()
				task.wait(0.25)
				if not (gui and gui.Parent) then return end
				local lift=TweenService:Create(root,TweenInfo.new(0.7,Enum.EasingStyle.Quint,Enum.EasingDirection.InOut),{Position=UDim2.fromScale(0,-1.05)})
				lift:Play()
				task.delay(1.2,destroy)
				lift.Completed:Wait()
				destroy()
			end)
		end
		return controls
	end)
	if built and type(api)=="table" then return api end
	if gui then pcall(function() gui:Destroy() end) end
	return none
end)()
boot.Step(0.06)
if not SESSION.Alive then return end
local GUN_TOOL_NAME="Gun"
local TARGET_NAME="GunDisplay"
local RED_TEXTURE_ID="rbxassetid://84961185975751"
local BLUE_TEXTURE_ID="rbxassetid://82435090032680"
local PURPLE_TEXTURE_ID="rbxassetid://88934686234709"
local VOIDSCOPE_TEXTURE_ID="rbxassetid://119603354495392"
local ROSESCOPE_TEXTURE_ID="rbxassetid://102809990017058"
local WHITESCOPE_TEXTURE_ID="rbxassetid://87412774611144"
local BUBBLEGUM_TEXTURE_ID="rbxassetid://96423569218035"
local LIGHTBLUE_TEXTURE_ID="rbxassetid://87793100140675"
local ICE_TEXTURE_ID="rbxassetid://96043953154939"
local PUSHEEN_TEXTURE_ID="rbxassetid://106600964138134"
local LION_TEXTURE_ID="rbxassetid://116461709864895"
local THANK_TEXTURE_ID="rbxassetid://123927061496632"
local RED_BEAM_COLOR=Color3.fromRGB(170,0,0)
local BLUE_BEAM_COLOR=Color3.fromRGB(20,45,110)
local PURPLE_BEAM_COLOR=Color3.fromRGB(115,35,170)
local ROSESCOPE_BEAM_COLOR=Color3.fromRGB(255,105,180)
local BUBBLEGUM_BEAM_COLOR=Color3.fromRGB(255,140,200)
local LIGHTBLUE_BEAM_COLOR=Color3.fromRGB(120,195,255)
local ICE_BEAM_COLOR=Color3.fromRGB(190,235,255)
local PUSHEEN_BEAM_COLOR=Color3.fromRGB(150,150,165)
local LION_BEAM_COLOR=Color3.fromRGB(225,155,50)
local WHITE=Color3.fromRGB(255,255,255)
local CURRENT_STYLE="Normal"
local TEXTURE_ID=nil
local BEAM_COLOR=nil
local selectedGunDisplay=nil
local equippedGun=nil
local originalDisplayTextures={}
local originalGunProperties={}
local connectedTools={}
local gunDescendantConnections={}
local toolEffectConnections={}
local Styles={{Name="Normal",Texture=nil,Beam=nil},{Name="RedScope",Texture=RED_TEXTURE_ID,Beam=RED_BEAM_COLOR},{Name="BlueScope",Texture=BLUE_TEXTURE_ID,Beam=BLUE_BEAM_COLOR},{Name="Purple",Texture=PURPLE_TEXTURE_ID,Beam=PURPLE_BEAM_COLOR},{Name="VoidScope",Texture=VOIDSCOPE_TEXTURE_ID,Beam=WHITE,VoidFade=true},{Name="Rosescope",Texture=ROSESCOPE_TEXTURE_ID,Beam=ROSESCOPE_BEAM_COLOR},{Name="WhiteScope",Texture=WHITESCOPE_TEXTURE_ID,Beam=WHITE},{Name="GhostScope",Texture=nil,Beam=WHITE,Ghost=true},{Name="BubbleGumScope",Texture=BUBBLEGUM_TEXTURE_ID,Beam=BUBBLEGUM_BEAM_COLOR},{Name="LightBlueScope",Texture=LIGHTBLUE_TEXTURE_ID,Beam=LIGHTBLUE_BEAM_COLOR},{Name="IceScope",Texture=ICE_TEXTURE_ID,Beam=ICE_BEAM_COLOR},{Name="PusheenScope",Texture=PUSHEEN_TEXTURE_ID,Beam=PUSHEEN_BEAM_COLOR},{Name="LionScope",Texture=LION_TEXTURE_ID,Beam=LION_BEAM_COLOR},{Name="ThankScope",Texture=THANK_TEXTURE_ID,Beam=WHITE}}
-- novos scopes (tabela única pra não estourar o limite de variáveis locais)
-- {Name, Label, ID, cor do beam}
local NEW_SCOPES={
	{"FrostScope","Frost Scope",97661012665208,Color3.fromRGB(170,225,255)},
	{"DuckyScope","Ducky Scope",90666931362345,Color3.fromRGB(255,214,64)},
	{"SakuraScope","Sakura Scope",121884390631993,Color3.fromRGB(255,150,185)},
	{"ChikawaScope","Chikawa Scope",120173638337067,Color3.fromRGB(255,190,205)},
	{"SantaScope","Santa Scope",123091814026251,Color3.fromRGB(205,30,40)},
	{"MidasScope","Midas Scope",80197250935624,Color3.fromRGB(255,215,80)},
	{"LightSakuraScope","Light Sakura Scope",122496410133469,Color3.fromRGB(255,205,220)},
	{"GoldScope","Gold Scope",74699081784253,Color3.fromRGB(212,160,30)},
	{"Y2KScope","Y2K Scope",110966386063796,WHITE},
	{"MarioScope","Mario Scope",140710807178311,Color3.fromRGB(230,40,40)},
	{"AngelScope","Angel Scope",118777697560803,Color3.fromRGB(255,245,210)},
	{"HeartScope","Heart Scope",140193710377061,Color3.fromRGB(255,70,110)},
	{"HeavenHellScope","Heaven & Hell Scope",76345251031797,Color3.fromRGB(220,70,70)},
	{"SaikiKScope","Saiki K Scope",137807865890801,Color3.fromRGB(250,150,195)},
	{"SunsetScope","Sunset Scope",122428184975351,Color3.fromRGB(255,130,70)},
	{"JeanScope","Jean Scope",113994397940086,Color3.fromRGB(70,120,200)},
	{"FantaScope","Fanta Scope",126565267010293,Color3.fromRGB(255,140,0)},
	{"EvergreenScope","Evergreen Scope",127244532535268,Color3.fromRGB(30,120,70)},
	{"TravelerScope","Traveler Scope",77452430286869,Color3.fromRGB(245,215,130)},
	{"PinkStarsScope","Pink Stars Scope",131561871030496,Color3.fromRGB(255,130,200)},
	{"WhiteMonsterScope","White Monster Scope",71534369915362,Color3.fromRGB(240,245,240)},
}
for _,entry in ipairs(NEW_SCOPES) do
	table.insert(Styles,{Name=entry[1],Texture="rbxassetid://"..entry[3],Beam=entry[4]})
end
-- ===================== HUB (funções do N4T) =====================
local okHub,N4T=pcall(function()
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")
local TextChatService = game:GetService("TextChatService")
local TextService = game:GetService("TextService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local HUBFN = {} -- funções do HUB (evita passar de 200 variáveis locais)

--========================================================
-- ESTADOS
--========================================================

local states = {
    ["ANIM ANTIGA"] = false,
    ["CONFETE"] = false,
    ["SOM DA ARMA"] = false,
    ["BALAO DE CHAT OLD"] = false,
    ["2023 XP"] = false,
    ["2023 SHIFT"] = false,
    ["2024 SHIFT"] = false,
    ["2023 QUALITY"] = false,
    ["TIRAR X DA GUN"] = false,
    ["VOICE 2023"] = false,
    ["SPEED COIL"] = false,
    ["GRAVITY COIL"] = false,
    ["SPEED OLD"] = false,
    ["ANTI INVALID"] = false
}

local onFunctions, offFunctions
local HOOKS = {}
local updateButton = function(name) if HOOKS.update then HOOKS.update(name) end end

--========================================================
-- BALAO DE CHAT OLD
--========================================================

local chatOldConnections = {}
local baloesChat = {}

local TEMPO_NA_TELA = 8
local MAX_BALOES = 4
local ALTURA_BASE = 1.83
local DISTANCIA_ENTRE_BALOES = 0.83
local DISTANCIA_MAXIMA = 100
local DISTANCIA_PONTINHOS = 45

function HUBFN.calcularTamanhoChat(texto)
    local bounds = TextService:GetTextSize(texto, 20, Enum.Font.SourceSans, Vector2.new(220, 1000))
    local largura = math.clamp(bounds.X + 16, 36, 240)
    local altura = math.clamp(bounds.Y + 8, 30, 120)
    return largura, altura
end

function HUBFN.reorganizarChat(plr)
    local lista = baloesChat[plr]
    if not lista then return end

    for i, guiObj in ipairs(lista) do
        if guiObj and guiObj.Parent then
            local distanciaDoNovo = #lista - i
            guiObj.StudsOffsetWorldSpace = Vector3.new(0, ALTURA_BASE + (distanciaDoNovo * DISTANCIA_ENTRE_BALOES), 0)

            local balao = guiObj:FindFirstChild("Balao")
            if balao then
                local ponta = balao:FindFirstChild("Ponta")
                if ponta then ponta.Visible = (i == #lista) end
            end
        end
    end
end

function HUBFN.removerBalaoChat(plr, guiObj)
    local lista = baloesChat[plr]
    if not lista then return end

    for i, item in ipairs(lista) do
        if item == guiObj then
            table.remove(lista, i)
            break
        end
    end

    if guiObj and guiObj.Parent then guiObj:Destroy() end
    HUBFN.reorganizarChat(plr)
end

function HUBFN.criarBalaoChat(plr, texto)
    if not states["BALAO DE CHAT OLD"] then return end
    local character = plr.Character
    if not character then return end
    local head = character:FindFirstChild("Head")
    if not head then return end

    baloesChat[plr] = baloesChat[plr] or {}
    local lista = baloesChat[plr]

    while #lista >= MAX_BALOES do
        local antigo = table.remove(lista, 1)
        if antigo then antigo:Destroy() end
    end

    local largura, altura = HUBFN.calcularTamanhoChat(texto)

    local guiObj = Instance.new("BillboardGui")
    guiObj.Name = "BalaoChatClassico"
    guiObj.Adornee = head
    guiObj.Size = UDim2.fromOffset(largura, altura + 12)
    guiObj.AlwaysOnTop = false
    guiObj.MaxDistance = DISTANCIA_MAXIMA
    guiObj.Parent = head

    local balao = Instance.new("Frame")
    balao.Name = "Balao"
    balao.AnchorPoint = Vector2.new(0.5, 0)
    balao.Position = UDim2.new(0.5, 0, 0, 0)
    balao.Size = UDim2.fromOffset(largura, altura)
    balao.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    balao.BorderSizePixel = 0
    balao.ZIndex = 2
    balao.Parent = guiObj

    local canto = Instance.new("UICorner")
    canto.CornerRadius = UDim.new(0, 4)
    canto.Parent = balao

    local label = Instance.new("TextLabel")
    label.Name = "Texto"
    label.BackgroundTransparency = 1
    label.Size = UDim2.new(1, -8, 1, 0)
    label.Position = UDim2.new(0, 4, 0, 0)
    label.Text = texto
    label.TextColor3 = Color3.fromRGB(57, 68, 76)
    label.TextSize = 20
    label.Font = Enum.Font.SourceSans
    label.TextWrapped = true
    label.TextXAlignment = Enum.TextXAlignment.Center
    label.TextYAlignment = Enum.TextYAlignment.Center
    label.ZIndex = 5
    label.Parent = balao

    local ponta = Instance.new("Frame")
    ponta.Name = "Ponta"
    ponta.AnchorPoint = Vector2.new(0.5, 0.5)
    ponta.Position = UDim2.new(0.5, 0, 1, 0)
    ponta.Size = UDim2.fromOffset(16, 14)
    ponta.Rotation = 45
    ponta.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    ponta.BorderSizePixel = 0
    ponta.ZIndex = 1
    ponta.Parent = balao

    local conexaoDistancia
    conexaoDistancia = RunService.RenderStepped:Connect(function()
        if not guiObj or not guiObj.Parent or not head then
            conexaoDistancia:Disconnect()
            return
        end

        local camera = Workspace.CurrentCamera
        if not camera then return end

        local dist = (camera.CFrame.Position - head.Position).Magnitude

        if dist >= DISTANCIA_PONTINHOS then
            label.Text = "..."
            label.TextSize = 24
            balao.Size = UDim2.fromOffset(45, 28)
            guiObj.Size = UDim2.fromOffset(45, 40)
        else
            label.Text = texto
            label.TextSize = 20
            balao.Size = UDim2.fromOffset(largura, altura)
            guiObj.Size = UDim2.fromOffset(largura, altura + 12)
        end
    end)

    table.insert(lista, guiObj)
    HUBFN.reorganizarChat(plr)

    task.delay(TEMPO_NA_TELA, function()
        if conexaoDistancia then conexaoDistancia:Disconnect() end
        if guiObj and guiObj.Parent then HUBFN.removerBalaoChat(plr, guiObj) end
    end)
end

function HUBFN.balaoChatOldOn()
    local bubbleConfig = TextChatService:FindFirstChildOfClass("BubbleChatConfiguration")
    if bubbleConfig then bubbleConfig.Enabled = false end

    table.insert(chatOldConnections, TextChatService.MessageReceived:Connect(function(message)
        if not message.TextSource then return end
        local plr = Players:GetPlayerByUserId(message.TextSource.UserId)
        if plr then HUBFN.criarBalaoChat(plr, message.Text) end
    end))

    table.insert(chatOldConnections, Players.PlayerRemoving:Connect(function(plr)
        baloesChat[plr] = nil
    end))

    print("✅ BALAO DE CHAT OLD ON")
end

function HUBFN.balaoChatOldOff()
    for _, conn in ipairs(chatOldConnections) do
        pcall(function() conn:Disconnect() end)
    end
    chatOldConnections = {}

    for plr, lista in pairs(baloesChat) do
        for _, guiObj in ipairs(lista) do
            if guiObj and guiObj.Parent then guiObj:Destroy() end
        end
    end
    table.clear(baloesChat)

    local bubbleConfig = TextChatService:FindFirstChildOfClass("BubbleChatConfiguration")
    if bubbleConfig then bubbleConfig.Enabled = true end

    print("❌ BALAO DE CHAT OLD OFF")
end

--========================================================
-- 2023 QUALITY
--========================================================

local quality2023Connections = {}
local originalLightBrightness = {}

function HUBFN.ajustarLuzes2023()
    for _, v in pairs(Workspace:GetDescendants()) do
        if v:IsA("PointLight") or v:IsA("SpotLight") or v:IsA("SurfaceLight") then
            if not originalLightBrightness[v] then
                originalLightBrightness[v] = v.Brightness
            end
            v.Brightness = originalLightBrightness[v] * 0.5
        end
    end
end

function HUBFN.quality2023On()
    HUBFN.ajustarLuzes2023()

    table.insert(quality2023Connections, player.CharacterAdded:Connect(function()
        task.wait(0.5)
        if states["2023 QUALITY"] then
            HUBFN.ajustarLuzes2023()
        end
    end))

    table.insert(quality2023Connections, Workspace.DescendantAdded:Connect(function(v)
        if states["2023 QUALITY"] and (v:IsA("PointLight") or v:IsA("SpotLight") or v:IsA("SurfaceLight")) then
            task.wait()
            if not originalLightBrightness[v] then
                originalLightBrightness[v] = v.Brightness
            end
            v.Brightness = originalLightBrightness[v] * 0.5
        end
    end))

    print("✅ 2023 QUALITY ON")
end

function HUBFN.quality2023Off()
    for _, conn in ipairs(quality2023Connections) do
        pcall(function() conn:Disconnect() end)
    end
    quality2023Connections = {}

    for light, origBrightness in pairs(originalLightBrightness) do
        if light and light.Parent then
            light.Brightness = origBrightness
        end
    end
    originalLightBrightness = {}

    print("❌ 2023 QUALITY OFF")
end

--========================================================
-- TIRAR X DA GUN
--========================================================

local cleanGunConnections = {}

function HUBFN.processGunChild(child)
    if not states["TIRAR X DA GUN"] then return end
    if child:IsA("BillboardGui") or child:IsA("SurfaceGui") then
        child.Enabled = false
        table.insert(cleanGunConnections, child:GetPropertyChangedSignal("Enabled"):Connect(function()
            if states["TIRAR X DA GUN"] then child.Enabled = false end
        end))
    elseif child:IsA("ImageLabel") or child:IsA("ImageButton") or child:IsA("Decal") then
        if child.Name:lower() == "x" or child.Name:lower():find("cross") or child.Name:lower():find("block") then
            child.Visible = false
            child.Transparency = 1
        end
    end
end

function HUBFN.cleanWeaponX(tool)
    if not tool:IsA("Tool") or not states["TIRAR X DA GUN"] then return end

    for _, descendant in ipairs(tool:GetDescendants()) do
        HUBFN.processGunChild(descendant)
    end

    table.insert(cleanGunConnections, tool.DescendantAdded:Connect(HUBFN.processGunChild))
end

function HUBFN.setupCharacterGun(char)
    if not char then return end

    table.insert(cleanGunConnections, char.ChildAdded:Connect(HUBFN.cleanWeaponX))
    for _, child in pairs(char:GetChildren()) do
        HUBFN.cleanWeaponX(child)
    end
end

function HUBFN.tirarXGunOn()
    if player.Character then HUBFN.setupCharacterGun(player.Character) end
    table.insert(cleanGunConnections, player.CharacterAdded:Connect(HUBFN.setupCharacterGun))

    print("✅ TIRAR X DA GUN ON")
end

function HUBFN.tirarXGunOff()
    for _, conn in ipairs(cleanGunConnections) do
        pcall(function() conn:Disconnect() end)
    end
    cleanGunConnections = {}

    print("❌ TIRAR X DA GUN OFF")
end

--========================================================
-- ANIM ANTIGA
--========================================================

local originalRetargeting

pcall(function()
    originalRetargeting = workspace.Retargeting
end)

function HUBFN.animAntigaOn()
    pcall(function()
        workspace.Retargeting = Enum.AnimatorRetargetingMode.Disabled
    end)
    print("✅ ANIM ANTIGA ON")
end

function HUBFN.animAntigaOff()
    pcall(function()
        if originalRetargeting then
            workspace.Retargeting = originalRetargeting
        end
    end)
    print("❌ ANIM ANTIGA OFF")
end

--========================================================
-- CONFETE
--========================================================

local confeteConnections = {}
local LAG_DURATION = 1
local REPLICATION_LAG = 0.6

function HUBFN.simulateLag()
    if not states["CONFETE"] then return end
    local NetworkSettings = settings():GetService("NetworkSettings")

    pcall(function()
        NetworkSettings.IncomingReplicationLag = REPLICATION_LAG
        NetworkSettings.OutgoingReplicationLag = REPLICATION_LAG
    end)

    task.delay(LAG_DURATION, function()
        pcall(function()
            NetworkSettings.IncomingReplicationLag = 0
            NetworkSettings.OutgoingReplicationLag = 0
        end)
    end)
end

function HUBFN.monitorConfete(character)
    local humanoid = character:FindFirstChildOfClass("Humanoid") or character:WaitForChild("Humanoid", 5)
    if not humanoid then return end

    table.insert(confeteConnections, humanoid.Died:Connect(HUBFN.simulateLag))
end

function HUBFN.confeteOff()
    for _, connection in ipairs(confeteConnections) do
        pcall(function() connection:Disconnect() end)
    end
    confeteConnections = {}

    local NetworkSettings
    pcall(function()
        NetworkSettings = settings():GetService("NetworkSettings")
    end)
    if NetworkSettings then
        pcall(function()
            NetworkSettings.IncomingReplicationLag = 0
            NetworkSettings.OutgoingReplicationLag = 0
        end)
    end

    print("❌ CONFETE OFF")
end

function HUBFN.confeteOn()
    HUBFN.confeteOff()
    states["CONFETE"] = true

    for _, plr in ipairs(Players:GetPlayers()) do
        if plr.Character then HUBFN.monitorConfete(plr.Character) end
        table.insert(confeteConnections, plr.CharacterAdded:Connect(HUBFN.monitorConfete))
    end

    table.insert(confeteConnections, Players.PlayerAdded:Connect(function(plr)
        table.insert(confeteConnections, plr.CharacterAdded:Connect(HUBFN.monitorConfete))
    end))

    print("✅ CONFETE ON")
end

--========================================================
-- SOM DA ARMA
--========================================================

local weaponSound
local weaponConnections = {}
local SOUND_ID = "rbxassetid://6968135315"
local TARGET_TOOL_NAME = "Gun"
local COOLDOWN_DURATION = 5

function HUBFN.weaponSoundOn()
    weaponSound = Instance.new("Sound")
    weaponSound.SoundId = SOUND_ID
    weaponSound.Volume = 1
    weaponSound.Parent = SoundService

    local function setupCharacter(character)
        local humanoid = character:WaitForChild("Humanoid", 10)
        local animator = humanoid and humanoid:WaitForChild("Animator", 10)
        if not animator then return end

        local lastUnequippedTime = 0

        table.insert(weaponConnections, animator.AnimationPlayed:Connect(function(track)
            if not states["SOM DA ARMA"] then return end
            local tool = character:FindFirstChildOfClass("Tool")
            local isHoldingGun = tool and tool.Name == TARGET_TOOL_NAME
            local timeSinceUnequip = tick() - lastUnequippedTime

            if (isHoldingGun or timeSinceUnequip <= COOLDOWN_DURATION) and track.Priority == Enum.AnimationPriority.Action then
                track:Stop()
            end
        end))

        table.insert(weaponConnections, character.ChildAdded:Connect(function(child)
            if child:IsA("Tool") and child.Name == TARGET_TOOL_NAME and weaponSound then
                weaponSound:Play()
            end
        end))

        table.insert(weaponConnections, character.ChildRemoved:Connect(function(child)
            if child:IsA("Tool") and child.Name == TARGET_TOOL_NAME then
                if weaponSound then weaponSound:Play() end
                lastUnequippedTime = tick()
            end
        end))
    end

    if player.Character then setupCharacter(player.Character) end
    table.insert(weaponConnections, player.CharacterAdded:Connect(setupCharacter))

    print("✅ SOM DA ARMA ON")
end

function HUBFN.weaponSoundOff()
    for _, connection in ipairs(weaponConnections) do
        pcall(function() connection:Disconnect() end)
    end
    weaponConnections = {}

    if weaponSound then
        weaponSound:Destroy()
        weaponSound = nil
    end

    print("❌ SOM DA ARMA OFF")
end

--========================================================
-- 2023 XP
--========================================================

local xpConnections = {}
local originalPositions = {} -- objeto -> {base, movido}

local function empurrarXP(alvo)
    if originalPositions[alvo] then return end
    local data = {base = alvo.Position}
    originalPositions[alvo] = data
    local function aplicar()
        data.movido = data.base + UDim2.new(0, 0, 0, 35)
        alvo.Position = data.movido
    end
    -- se o jogo recolocar no lugar, move de novo
    table.insert(xpConnections, alvo:GetPropertyChangedSignal("Position"):Connect(function()
        if states["2023 XP"] and alvo.Position ~= data.movido then
            data.base = alvo.Position
            aplicar()
        end
    end))
    aplicar()
end

function HUBFN.configurarXP(obj)
    if not obj:IsA("TextLabel") then return end
    local gui = obj:FindFirstAncestorOfClass("ScreenGui")
    if gui and string.sub(gui.Name, 1, 6) == "Angell" then return end -- nunca mexe no próprio painel

    local function atualizar()
        if not states["2023 XP"] then return end
        -- só a palavra "xp" (antes pegava também "expira", "experiência"...)
        if string.find(obj.Text:lower(), "%f[%a]xp%f[%A]") then
            local pai = obj.Parent
            if pai and pai:IsA("GuiObject") then empurrarXP(pai) end
        end
        if string.match(obj.Text, "%dm%s*%d+s") then empurrarXP(obj) end
    end

    table.insert(xpConnections, obj:GetPropertyChangedSignal("Text"):Connect(atualizar))
    atualizar()
end

function HUBFN.xp2023On()
    for _, v in ipairs(player.PlayerGui:GetDescendants()) do
        HUBFN.configurarXP(v)
    end

    table.insert(xpConnections, player.PlayerGui.DescendantAdded:Connect(HUBFN.configurarXP))
    print("✅ 2023 XP ON")
end

function HUBFN.xp2023Off()
    for _, connection in ipairs(xpConnections) do
        pcall(function() connection:Disconnect() end)
    end
    xpConnections = {}

    for element, data in pairs(originalPositions) do
        if element and element.Parent then
            element.Position = data.base
        end
    end
    originalPositions = {}

    print("❌ 2023 XP OFF")
end

--========================================================
-- 2023 SHIFT
--========================================================

local shift2023Connections = {}

function HUBFN.applyToHumanoid2023(hum)
    if hum:IsA("Humanoid") then
        hum.AutomaticScalingEnabled = false
    end
end

function HUBFN.scanCharacter2023(character)
    if not character then return end
    for _, obj in pairs(character:GetDescendants()) do
        HUBFN.applyToHumanoid2023(obj)
    end

    table.insert(shift2023Connections, character.DescendantAdded:Connect(function(obj)
        if states["2023 SHIFT"] then
            HUBFN.applyToHumanoid2023(obj)
        end
    end))
end

function HUBFN.shift2023On()
    if player.Character then
        HUBFN.scanCharacter2023(player.Character)
    end

    table.insert(shift2023Connections, player.CharacterAdded:Connect(function(character)
        if states["2023 SHIFT"] then
            HUBFN.scanCharacter2023(character)
        end
    end))

    print("✅ 2023 SHIFT ON")
end

function HUBFN.shift2023Off()
    for _, connection in ipairs(shift2023Connections) do
        pcall(function() connection:Disconnect() end)
    end
    shift2023Connections = {}

    if player.Character then
        local hum = player.Character:FindFirstChildOfClass("Humanoid")
        if hum then
            hum.AutomaticScalingEnabled = true
        end
    end

    print("❌ 2023 SHIFT OFF")
end

--========================================================
-- 2024 SHIFT
--========================================================

local shift2024Connections = {}
local shiftOffset2024 = Vector3.new(1.2, 0.8, 0)
local normalOffset2024 = Vector3.new(0, 0, 0)
local humanoid2024
local isShiftLocked2024 = false

function HUBFN.shift2024Off()
    for _, connection in ipairs(shift2024Connections) do
        pcall(function() connection:Disconnect() end)
    end
    shift2024Connections = {}

    if humanoid2024 and humanoid2024.Parent then
        humanoid2024.CameraOffset = normalOffset2024
    end

    humanoid2024 = nil
    isShiftLocked2024 = false
    print("❌ 2024 SHIFT OFF")
end

function HUBFN.shift2024On()
    -- Evita conexões duplicadas se ligar novamente.
    HUBFN.shift2024Off()

    local function onCharacterAdded(character)
        humanoid2024 = character:WaitForChild("Humanoid", 10)
        if humanoid2024 then
            humanoid2024.CameraOffset = normalOffset2024
            isShiftLocked2024 = false
        end
    end

    table.insert(shift2024Connections, player.CharacterAdded:Connect(onCharacterAdded))

    if player.Character then
        onCharacterAdded(player.Character)
    end

    table.insert(shift2024Connections, RunService.RenderStepped:Connect(function()
        if not states["2024 SHIFT"] or not humanoid2024 then return end

        if UserInputService.MouseBehavior == Enum.MouseBehavior.LockCenter then
            if not isShiftLocked2024 then
                isShiftLocked2024 = true
                humanoid2024.CameraOffset = shiftOffset2024
            end
        else
            if isShiftLocked2024 then
                isShiftLocked2024 = false
                humanoid2024.CameraOffset = normalOffset2024
            end
        end
    end))

    print("✅ 2024 SHIFT ON")
end

--========================================================
-- VOICE 2023
--========================================================
local voice2023Connections = {}
local RAW_ASSET_ID = "97664450574335"
local IMAGE_URI = "rbxthumb://type=Asset&id=" .. RAW_ASSET_ID .. "&w=420&h=420"
function HUBFN.voice2023Create(char)
    if not states["VOICE 2023"] then return end
    local head = char:WaitForChild("Head", 5)
    if not head then return end
    local existing = head:FindFirstChild("CustomVoiceBubble")
    if existing then existing:Destroy() end
    local billboard = Instance.new("BillboardGui")
    billboard.Name = "CustomVoiceBubble"; billboard.Size = UDim2.new(0,30,0,30); billboard.StudsOffset = Vector3.new(0,2.2,0); billboard.AlwaysOnTop=true; billboard.Active=true; billboard.Adornee=head; billboard.Parent=head
    local button=Instance.new("TextButton"); button.Name="BubbleButton"; button.Size=UDim2.new(1,0,1,0); button.BackgroundColor3=Color3.fromRGB(240,240,240); button.BorderSizePixel=0; button.Text=""; button.AutoButtonColor=true; button.Active=true; button.Selectable=true; button.ClipsDescendants=false; button.Parent=billboard
    local c=Instance.new("UICorner"); c.CornerRadius=UDim.new(0,8); c.Parent=button
    local tailHolder=Instance.new("Frame"); tailHolder.Name="TailHolder"; tailHolder.Size=UDim2.new(0,12,0,8); tailHolder.Position=UDim2.new(0.5,-6,1,-1); tailHolder.BackgroundTransparency=1; tailHolder.ClipsDescendants=true; tailHolder.Parent=button
    local rotatedSquare=Instance.new("Frame"); rotatedSquare.Name="PyramidTail"; rotatedSquare.Size=UDim2.new(0,8,0,8); rotatedSquare.Position=UDim2.new(0.5,-4,0,-4); rotatedSquare.Rotation=45; rotatedSquare.BackgroundColor3=Color3.fromRGB(240,240,240); rotatedSquare.BorderSizePixel=0; rotatedSquare.Parent=tailHolder
    local micIcon=Instance.new("ImageLabel"); micIcon.Name="MicIcon"; micIcon.Size=UDim2.new(0,18,0,18); micIcon.Position=UDim2.new(0.5,0,0.5,0); micIcon.AnchorPoint=Vector2.new(0.5,0.5); micIcon.BackgroundTransparency=1; micIcon.Image=IMAGE_URI; micIcon.ScaleType=Enum.ScaleType.Fit; micIcon.Parent=button
    local redSlash=Instance.new("Frame"); redSlash.Name="RedMuteSlash"; redSlash.Size=UDim2.new(0,18,0,2.5); redSlash.Position=UDim2.new(0.5,0,0.5,0); redSlash.AnchorPoint=Vector2.new(0.5,0.5); redSlash.Rotation=-45; redSlash.BackgroundColor3=Color3.fromRGB(215,65,65); redSlash.BorderSizePixel=0; redSlash.Visible=true; redSlash.Parent=button
    local lc=Instance.new("UICorner"); lc.CornerRadius=UDim.new(1,0); lc.Parent=redSlash
    local isMuted=true
    local function toggleVisualState() isMuted=not isMuted; redSlash.Visible=isMuted; micIcon.ImageColor3=isMuted and Color3.fromRGB(255,255,255) or Color3.fromRGB(45,180,105) end
    table.insert(voice2023Connections, button.MouseButton1Click:Connect(toggleVisualState))
    table.insert(voice2023Connections, button.TouchTap:Connect(toggleVisualState))
end
function HUBFN.voice2023On()
    if player.Character then task.spawn(HUBFN.voice2023Create, player.Character) end
    table.insert(voice2023Connections, player.CharacterAdded:Connect(HUBFN.voice2023Create))
    print("✅ VOICE 2023 ON")
end
function HUBFN.voice2023Off()
    for _,c in ipairs(voice2023Connections) do pcall(function() c:Disconnect() end) end; voice2023Connections={}
    if player.Character then local h=player.Character:FindFirstChild("Head"); if h then local b=h:FindFirstChild("CustomVoiceBubble"); if b then b:Destroy() end end end
    print("❌ VOICE 2023 OFF")
end

--========================================================
-- SPEED COIL
--========================================================

local SPEED_COIL_SPEED = 32
local COIL_MESH_ID = "rbxassetid://16606212"
local SPEED_MESH_TEXTURE = "rbxassetid://99170547"
local SPEED_COIL_ICON = "rbxassetid://99170415"
local SPEED_COIL_SOUND = "rbxassetid://99173388"

local speedCoilCharacterConnection
local speedCoilTool
local speedCoilOriginalWalkSpeed
local speedCoilEffectHumanoid

function HUBFN.removeSpeedCoilEffect()
    if speedCoilEffectHumanoid and speedCoilEffectHumanoid.Parent and speedCoilOriginalWalkSpeed ~= nil then
        pcall(function()
            speedCoilEffectHumanoid.WalkSpeed = speedCoilOriginalWalkSpeed
        end)
    end
    speedCoilEffectHumanoid = nil
    speedCoilOriginalWalkSpeed = nil
end

function HUBFN.createSpeedCoil()
    local tool = Instance.new("Tool")
    tool.Name = "Zoewar Coil"
    tool.ToolTip = "Speed Up!"
    tool.CanBeDropped = false
    tool.RequiresHandle = true
    tool.TextureId = SPEED_COIL_ICON
    tool:SetAttribute("CoilType", "Speed")

    local handle = Instance.new("Part")
    handle.Name = "Handle"
    handle.Size = Vector3.new(1, 1.2, 2)
    handle.CanCollide = false
    handle.Massless = true
    handle.Parent = tool

    local mesh = Instance.new("SpecialMesh")
    mesh.MeshType = Enum.MeshType.FileMesh
    mesh.MeshId = COIL_MESH_ID
    mesh.TextureId = SPEED_MESH_TEXTURE
    mesh.Scale = Vector3.new(0.7, 0.7, 0.7)
    mesh.Parent = handle

    local sound = Instance.new("Sound")
    sound.Name = "CoilSound"
    sound.SoundId = SPEED_COIL_SOUND
    sound.Volume = 1
    sound.Parent = handle

    tool.Equipped:Connect(function()
        if not states["SPEED COIL"] then return end
        HUBFN.removeSpeedCoilEffect()
        local character = player.Character
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        if not humanoid then return end
        speedCoilEffectHumanoid = humanoid
        speedCoilOriginalWalkSpeed = humanoid.WalkSpeed
        humanoid.WalkSpeed = SPEED_COIL_SPEED
        sound:Play()
    end)

    tool.Unequipped:Connect(HUBFN.removeSpeedCoilEffect)
    return tool
end

function HUBFN.findCoil(coilType)
    local backpack = player:FindFirstChild("Backpack")
    if backpack then
        for _, item in ipairs(backpack:GetChildren()) do
            if item:IsA("Tool") and item:GetAttribute("CoilType") == coilType then
                return item
            end
        end
    end
    if player.Character then
        for _, item in ipairs(player.Character:GetChildren()) do
            if item:IsA("Tool") and item:GetAttribute("CoilType") == coilType then
                return item
            end
        end
    end
    return nil
end

function HUBFN.destroyCoilsOfType(coilType)
    local backpack = player:FindFirstChild("Backpack")
    if backpack then
        for _, item in ipairs(backpack:GetChildren()) do
            if item:IsA("Tool") and item:GetAttribute("CoilType") == coilType then
                item:Destroy()
            end
        end
    end
    if player.Character then
        for _, item in ipairs(player.Character:GetChildren()) do
            if item:IsA("Tool") and item:GetAttribute("CoilType") == coilType then
                item:Destroy()
            end
        end
    end
end

function HUBFN.ensureSpeedCoil()
    local found = HUBFN.findCoil("Speed")
    if found then
        speedCoilTool = found
        return
    end
    local backpack = player:FindFirstChild("Backpack") or player:WaitForChild("Backpack", 10)
    if backpack and states["SPEED COIL"] then
        speedCoilTool = HUBFN.createSpeedCoil()
        speedCoilTool.Parent = backpack
    end
end

function HUBFN.speedCoilOff()
    if speedCoilCharacterConnection then
        pcall(function() speedCoilCharacterConnection:Disconnect() end)
        speedCoilCharacterConnection = nil
    end
    HUBFN.removeSpeedCoilEffect()
    HUBFN.destroyCoilsOfType("Speed")
    speedCoilTool = nil
    print("❌ SPEED COIL OFF")
end

function HUBFN.speedCoilOn()
    HUBFN.speedCoilOff()
    HUBFN.ensureSpeedCoil()
    speedCoilCharacterConnection = player.CharacterAdded:Connect(function()
        task.wait(0.6)
        if states["SPEED COIL"] then
            HUBFN.ensureSpeedCoil()
        end
    end)
    print("✅ SPEED COIL ON")
end

--========================================================
-- GRAVITY COIL
--========================================================

local GRAVITY_REDUCTION = 0.62
local GRAVITY_MESH_TEXTURE = "rbxassetid://16606141"
local GRAVITY_COIL_ICON = "rbxassetid://16619617"
local GRAVITY_COIL_SOUND = "rbxassetid://16619553"

local gravityCoilCharacterConnection
local gravityCoilTool
local gravityCoilHeartbeat
local gravityCoilForce
local gravityCoilHumanoid
local gravityCoilOldJumpPower
local gravityCoilOldJumpHeight
local gravityCoilUseJumpPower

function HUBFN.removeGravityCoilEffect()
    if gravityCoilHeartbeat then
        pcall(function() gravityCoilHeartbeat:Disconnect() end)
        gravityCoilHeartbeat = nil
    end
    if gravityCoilForce then
        pcall(function() gravityCoilForce:Destroy() end)
        gravityCoilForce = nil
    end
    if gravityCoilHumanoid and gravityCoilHumanoid.Parent then
        pcall(function()
            if gravityCoilUseJumpPower then
                gravityCoilHumanoid.JumpPower = gravityCoilOldJumpPower
            else
                gravityCoilHumanoid.JumpHeight = gravityCoilOldJumpHeight
            end
        end)
    end
    gravityCoilHumanoid = nil
    gravityCoilOldJumpPower = nil
    gravityCoilOldJumpHeight = nil
    gravityCoilUseJumpPower = nil
end

function HUBFN.createGravityCoil()
    local tool = Instance.new("Tool")
    tool.Name = "Zoewar Coil"
    tool.ToolTip = "Jump higher!"
    tool.CanBeDropped = false
    tool.RequiresHandle = true
    tool.TextureId = GRAVITY_COIL_ICON
    tool:SetAttribute("CoilType", "Gravity")

    local handle = Instance.new("Part")
    handle.Name = "Handle"
    handle.Size = Vector3.new(1, 1.2, 2)
    handle.CanCollide = false
    handle.Massless = true
    handle.Parent = tool

    local mesh = Instance.new("SpecialMesh")
    mesh.MeshType = Enum.MeshType.FileMesh
    mesh.MeshId = COIL_MESH_ID
    mesh.TextureId = GRAVITY_MESH_TEXTURE
    mesh.Scale = Vector3.new(0.7, 0.7, 0.7)
    mesh.Parent = handle

    local sound = Instance.new("Sound")
    sound.Name = "CoilSound"
    sound.SoundId = GRAVITY_COIL_SOUND
    sound.Volume = 1
    sound.Parent = handle

    tool.Equipped:Connect(function()
        if not states["GRAVITY COIL"] then return end
        HUBFN.removeGravityCoilEffect()

        local character = player.Character
        if not character then return end
        local humanoid = character:FindFirstChildOfClass("Humanoid")
        local root = character:FindFirstChild("HumanoidRootPart")
        if not humanoid or not root then return end

        sound:Play()

        gravityCoilHumanoid = humanoid
        gravityCoilOldJumpPower = humanoid.JumpPower
        gravityCoilOldJumpHeight = humanoid.JumpHeight
        gravityCoilUseJumpPower = humanoid.UseJumpPower

        gravityCoilForce = Instance.new("BodyForce")
        gravityCoilForce.Name = "GravityCoilEffect"
        gravityCoilForce.Force = Vector3.new(0, root.AssemblyMass * workspace.Gravity * GRAVITY_REDUCTION, 0)
        gravityCoilForce.Parent = root

        if gravityCoilUseJumpPower then
            humanoid.JumpPower = 60
        else
            humanoid.JumpHeight = 12
        end

        gravityCoilHeartbeat = RunService.Heartbeat:Connect(function()
            if not states["GRAVITY COIL"]
                or tool.Parent ~= character
                or not character.Parent
                or not humanoid.Parent
                or not root.Parent then
                HUBFN.removeGravityCoilEffect()
                return
            end

            if gravityCoilForce and gravityCoilForce.Parent then
                gravityCoilForce.Force = Vector3.new(0, root.AssemblyMass * workspace.Gravity * GRAVITY_REDUCTION, 0)
            end
        end)
    end)

    tool.Unequipped:Connect(HUBFN.removeGravityCoilEffect)
    return tool
end

function HUBFN.ensureGravityCoil()
    local found = HUBFN.findCoil("Gravity")
    if found then
        gravityCoilTool = found
        return
    end
    local backpack = player:FindFirstChild("Backpack") or player:WaitForChild("Backpack", 10)
    if backpack and states["GRAVITY COIL"] then
        gravityCoilTool = HUBFN.createGravityCoil()
        gravityCoilTool.Parent = backpack
    end
end

function HUBFN.gravityCoilOff()
    if gravityCoilCharacterConnection then
        pcall(function() gravityCoilCharacterConnection:Disconnect() end)
        gravityCoilCharacterConnection = nil
    end
    HUBFN.removeGravityCoilEffect()
    HUBFN.destroyCoilsOfType("Gravity")
    gravityCoilTool = nil
    print("❌ GRAVITY COIL OFF")
end

function HUBFN.gravityCoilOn()
    HUBFN.gravityCoilOff()
    HUBFN.ensureGravityCoil()
    gravityCoilCharacterConnection = player.CharacterAdded:Connect(function()
        task.wait(0.6)
        if states["GRAVITY COIL"] then
            HUBFN.ensureGravityCoil()
        end
    end)
    print("✅ GRAVITY COIL ON")
end

--========================================================
-- NOVOS SCRIPTS
-- SPEED OLD / ANTI INVALID
--========================================================

local NewFeatures = {}

--========================================================
-- SPEED OLD
--========================================================
do
    local connections = {}
    local activeGhost = nil
    local activeWeld = nil
    local currentOffset = CFrame.new()
    local masslessOriginals = setmetatable({}, {__mode = "k"})
    local GHOST_NAME = "N4T_SpeedOld_Ghost"

    local function disconnectAll()
        for _, connection in ipairs(connections) do
            pcall(function() connection:Disconnect() end)
        end
        table.clear(connections)
    end

    local function isGlitchTarget(child)
        if child:IsA("Tool") then return true end
        return string.find(string.lower(child.Name), "radio", 1, true) ~= nil
    end

    local function makeToolPartsMassless(child)
        for _, part in ipairs(child:GetDescendants()) do
            if part:IsA("BasePart") then
                if masslessOriginals[part] == nil then
                    masslessOriginals[part] = part.Massless
                end
                part.Massless = true
            end
        end
    end

    local function destroyGhost()
        if activeGhost then
            pcall(function() activeGhost:Destroy() end)
        end
        activeGhost = nil
        activeWeld = nil
    end

    local function deployGhostGlitch()
        if not states["SPEED OLD"] then return end
        local char = player.Character
        if not char then return end

        local root = char:FindFirstChild("HumanoidRootPart")
        local torso = char:FindFirstChild("Torso") or char:FindFirstChild("UpperTorso")
        if not torso or not root then return end

        local rawCF = root.CFrame:ToObjectSpace(torso.CFrame)
        currentOffset = CFrame.new(rawCF.Position * 1.9) * rawCF.Rotation

        local oldGhost = char:FindFirstChild(GHOST_NAME)
        if oldGhost then oldGhost:Destroy() end
        destroyGhost()

        local newGhost = Instance.new("Part")
        newGhost.Name = GHOST_NAME
        newGhost.Size = Vector3.new(1, 1, 1)
        local targetMass = 20
        local volume = newGhost.Size.X * newGhost.Size.Y * newGhost.Size.Z
        local requiredDensity = targetMass / volume
        newGhost.CustomPhysicalProperties = PhysicalProperties.new(requiredDensity, 0.7, 0.3, 1, 1)
        newGhost.CFrame = torso.CFrame
        newGhost.Transparency = 1
        newGhost.CanCollide = false
        newGhost.CanTouch = false
        newGhost.CanQuery = false
        newGhost.Parent = char

        local weld = Instance.new("Weld")
        weld.Part0 = torso
        weld.Part1 = newGhost
        weld.C0 = currentOffset
        weld.Parent = newGhost

        activeGhost = newGhost
        activeWeld = weld
    end

    local function setupCharacter(char)
        if not states["SPEED OLD"] or not char then return end

        local humanoid = char:FindFirstChildOfClass("Humanoid") or char:WaitForChild("Humanoid", 5)
        if humanoid then
            table.insert(connections, humanoid.Died:Connect(function()
                activeGhost = nil
                activeWeld = nil
            end))
        end

        task.defer(deployGhostGlitch)

        table.insert(connections, char.ChildAdded:Connect(function(child)
            if not states["SPEED OLD"] then return end
            if isGlitchTarget(child) then
                makeToolPartsMassless(child)
                deployGhostGlitch()
            end
        end))

        table.insert(connections, char.ChildRemoved:Connect(function(child)
            if states["SPEED OLD"] and isGlitchTarget(child) then
                deployGhostGlitch()
            end
        end))
    end

    function NewFeatures.speedOldOn()
        NewFeatures.speedOldOff()
        states["SPEED OLD"] = true

        if player.Character then setupCharacter(player.Character) end
        table.insert(connections, player.CharacterAdded:Connect(function(char)
            task.wait(0.15)
            setupCharacter(char)
        end))
        table.insert(connections, RunService.Heartbeat:Connect(function()
            if not states["SPEED OLD"] then return end
            if activeWeld and activeWeld.Parent then
                activeWeld.C0 = currentOffset
            elseif player.Character then
                deployGhostGlitch()
            end
        end))

        print("✅ SPEED OLD ON")
    end

    function NewFeatures.speedOldOff()
        disconnectAll()
        destroyGhost()

        if player.Character then
            local old = player.Character:FindFirstChild(GHOST_NAME)
            if old then pcall(function() old:Destroy() end) end
        end

        for part, oldMassless in pairs(masslessOriginals) do
            if part and part.Parent then
                pcall(function() part.Massless = oldMassless end)
            end
        end
        masslessOriginals = setmetatable({}, {__mode = "k"})
        currentOffset = CFrame.new()
        print("❌ SPEED OLD OFF")
    end
end

--========================================================
-- ANTI INVALID (bloqueia pegar moedas — só no seu client)
--========================================================

do
    local coinConnection
    local touchedCoins = setmetatable({}, {__mode = "k"})

    local function blockCoin(obj)
        if not obj:IsA("BasePart") or not obj.Name:lower():find("coin") then return end
        if not touchedCoins[obj] then
            touchedCoins[obj] = {CanTouch = obj.CanTouch, CanCollide = obj.CanCollide}
        end
        for _, child in ipairs(obj:GetChildren()) do
            if child:IsA("TouchTransmitter") then child:Destroy() end
        end
        obj.CanTouch = false
        obj.CanCollide = false
    end

    function NewFeatures.antiInvalidOn()
        if coinConnection then coinConnection:Disconnect() end
        for _, obj in ipairs(workspace:GetDescendants()) do
            pcall(blockCoin, obj)
        end
        coinConnection = workspace.DescendantAdded:Connect(function(obj)
            if not states["ANTI INVALID"] then return end
            task.wait(0.1)
            if obj.Parent then pcall(blockCoin, obj) end
        end)
        print("✅ ANTI INVALID ON")
    end

    function NewFeatures.antiInvalidOff()
        if coinConnection then coinConnection:Disconnect() coinConnection = nil end
        for obj, original in pairs(touchedCoins) do
            touchedCoins[obj] = nil
            if obj.Parent then
                pcall(function()
                    obj.CanTouch = original.CanTouch
                    obj.CanCollide = original.CanCollide
                end)
            end
        end
        print("❌ ANTI INVALID OFF")
    end
end

--========================================================
-- FUNÇÕES ON / OFF
--========================================================

onFunctions = {
    ["ANIM ANTIGA"] = HUBFN.animAntigaOn,
    ["CONFETE"] = HUBFN.confeteOn,
    ["SOM DA ARMA"] = HUBFN.weaponSoundOn,
    ["BALAO DE CHAT OLD"] = HUBFN.balaoChatOldOn,
    ["2023 XP"] = HUBFN.xp2023On,
    ["2023 SHIFT"] = HUBFN.shift2023On,
    ["2024 SHIFT"] = HUBFN.shift2024On,
    ["2023 QUALITY"] = HUBFN.quality2023On,
    ["TIRAR X DA GUN"] = HUBFN.tirarXGunOn,
    ["VOICE 2023"] = HUBFN.voice2023On,
    ["SPEED COIL"] = HUBFN.speedCoilOn,
    ["GRAVITY COIL"] = HUBFN.gravityCoilOn,
    ["SPEED OLD"] = NewFeatures.speedOldOn,
    ["ANTI INVALID"] = NewFeatures.antiInvalidOn
}

offFunctions = {
    ["ANIM ANTIGA"] = HUBFN.animAntigaOff,
    ["CONFETE"] = HUBFN.confeteOff,
    ["SOM DA ARMA"] = HUBFN.weaponSoundOff,
    ["BALAO DE CHAT OLD"] = HUBFN.balaoChatOldOff,
    ["2023 XP"] = HUBFN.xp2023Off,
    ["2023 SHIFT"] = HUBFN.shift2023Off,
    ["2024 SHIFT"] = HUBFN.shift2024Off,
    ["2023 QUALITY"] = HUBFN.quality2023Off,
    ["TIRAR X DA GUN"] = HUBFN.tirarXGunOff,
    ["VOICE 2023"] = HUBFN.voice2023Off,
    ["SPEED COIL"] = HUBFN.speedCoilOff,
    ["GRAVITY COIL"] = HUBFN.gravityCoilOff,
    ["SPEED OLD"] = NewFeatures.speedOldOff,
    ["ANTI INVALID"] = NewFeatures.antiInvalidOff
}

local api={states=states,hooks=HOOKS}
function api.toggle(name)
    local fnOn,fnOff=onFunctions[name],offFunctions[name]
    if not fnOn then return end
    states[name]=not states[name]
    updateButton(name)
    if states[name] then task.spawn(fnOn) elseif fnOff then task.spawn(fnOff) end
end
function api.shutdown()
    for name,enabled in pairs(states) do
        if enabled then
            states[name]=false
            local fnOff=offFunctions[name]
            if fnOff then pcall(fnOff) end
        end
    end
end
return api
end)
if not okHub then warn("[Angell] funções do HUB indisponíveis: "..tostring(N4T)) N4T=nil end
boot.Step(0.3)
if not SESSION.Alive then return end

-- ===================== LUGER (cor/textura na arma real, sem trocar o modelo) =====================
local LUGER_STYLE=nil
-- {Nome, Label, cor da tinta, cor do feixe, chroma?, textura opcional (ID de IMAGEM), cor da bolinha}
-- a tinta multiplica a textura original da arma; pra usar uma textura de verdade, preencha o 6º campo
local LUGER_LIST={
	{"RedLuger","Red Luger",Color3.fromRGB(255,50,50),Color3.fromRGB(200,30,30)},
	{"GreenLuger","Green Luger",Color3.fromRGB(60,255,110),Color3.fromRGB(40,180,80)},
	{"GoldLuger","Gold Luger",Color3.fromRGB(255,205,60),Color3.fromRGB(255,200,60)},
	{"BlueLuger","Blue Luger",Color3.fromRGB(70,120,255),Color3.fromRGB(60,120,255)},
	{"RoseLuger","Rose Luger",ROSESCOPE_BEAM_COLOR,ROSESCOPE_BEAM_COLOR},
	{"PurpleLuger","Purple Luger",Color3.fromRGB(175,80,255),PURPLE_BEAM_COLOR},
	{"CyanLuger","Cyan Luger",Color3.fromRGB(50,230,255),Color3.fromRGB(40,200,230)},
	{"OrangeLuger","Orange Luger",Color3.fromRGB(255,140,40),Color3.fromRGB(240,120,30)},
	{"BlackLuger","Black Luger",Color3.new(1,1,1),Color3.fromRGB(40,40,46),false,"rbxassetid://95387789",Color3.fromRGB(60,60,68)},
	{"ChromaLuger","Chroma Luger",Color3.new(1,1,1),nil,true},
}
for _,l in ipairs(LUGER_LIST) do
	table.insert(Styles,{Name=l[1],Texture=l[6],Beam=l[4],Luger=true,Tint=l[3],Chroma=l[5]})
end
if workspace.CurrentCamera then for _,o in ipairs(workspace.CurrentCamera:GetChildren()) do if o.Name=="AngellLuger" then o:Destroy() end end end
local function lugerColor()
	local style=LUGER_STYLE
	if not style then return Color3.new(1,1,1) end
	if style.Chroma then return Color3.fromHSV((os.clock()*0.2)%1,0.75,1) end
	return style.Tint or Color3.new(1,1,1)
end
local function lugerSet(o,color)
	if o:IsA("MeshPart") or o:IsA("SurfaceAppearance") then o.Color=color
	elseif o:IsA("SpecialMesh") then o.VertexColor=Vector3.new(color.R,color.G,color.B)
	elseif o:IsA("Decal") or o:IsA("Texture") then o.Color3=color end
end
local function lugerPaint(o,save)
	if not LUGER_STYLE then return end
	if o:IsA("MeshPart") then
		if TEXTURE_ID then save(o,"TextureID") o.TextureID=TEXTURE_ID end
		save(o,"Color")
	elseif o:IsA("SpecialMesh") then
		if TEXTURE_ID then save(o,"TextureId") o.TextureId=TEXTURE_ID end
		save(o,"VertexColor")
	elseif o:IsA("SurfaceAppearance") then save(o,"Color")
	elseif o:IsA("Decal") or o:IsA("Texture") then save(o,"Color3")
	else return end
	lugerSet(o,lugerColor())
end

-- texturas que são Decal (não Imagem) não funcionam em TextureID: converte sozinho
local resolvedTextures={}
-- cache em disco das texturas já convertidas (Decal -> imagem): nas próximas execuções não precisa baixar/converter nada
local texCache={Data={},File="Angell_texturas.json",Pending=false}
do
	local HttpService=game:GetService("HttpService")
	pcall(function()
		if isfile and readfile and isfile(texCache.File) then
			local data=HttpService:JSONDecode(readfile(texCache.File))
			if type(data)=="table" then
				for id,value in pairs(data) do
					if type(id)=="string" and type(value)=="string" then texCache.Data[id]=value end
				end
			end
		end
	end)
	function texCache.Save()
		if not writefile or texCache.Pending then return end
		texCache.Pending=true
		task.delay(1.5,function()
			texCache.Pending=false
			pcall(function() writefile(texCache.File,HttpService:JSONEncode(texCache.Data)) end)
		end)
	end
end
local function textureOf(obj)
	local source=nil
	if obj:IsA("Decal") or obj:IsA("Texture") then source=obj
	else source=obj:FindFirstChildWhichIsA("Decal",true) or obj:FindFirstChildWhichIsA("Texture",true) end
	local texture=source and source.Texture
	pcall(function() obj:Destroy() end)
	if texture and texture~="" then return texture end
	return nil
end
local function resolveTexture(id,quiet)
	if not id then return nil end
	if resolvedTextures[id] then return resolvedTextures[id] end
	local cached=texCache.Data[id]
	if cached then
		resolvedTextures[id]=cached
		return cached
	end
	local number=tonumber(string.match(id,"%d+"))
	local isDecal=true
	if number then
		local ok,info=pcall(function() return game:GetService("MarketplaceService"):GetProductInfo(number,Enum.InfoType.Asset) end)
		if ok and type(info)=="table" and info.AssetTypeId and info.AssetTypeId~=13 then isDecal=false end
	end
	local verified=not isDecal
	local result=id
	if isDecal and number then
		local found=nil
		local ok,objects=pcall(function() return game:GetObjects(id) end)
		if ok and type(objects)=="table" then
			for _,obj in ipairs(objects) do
				local texture=textureOf(obj)
				if texture and not found then found=texture end
			end
		end
		if not found then
			local ok2,model=pcall(function() return game:GetService("InsertService"):LoadAsset(number) end)
			if ok2 and typeof(model)=="Instance" then found=textureOf(model) end
		end
		if found then
			result=found
			verified=true
		else
			if not quiet then warn("[Angell] não consegui converter a textura "..tostring(number).." (Decal) em imagem; use o ID da IMAGEM (Asset Manager > Images)") end
		end
	end
	resolvedTextures[id]=result
	if verified and type(result)=="string" then
		texCache.Data[id]=result
		texCache.Save()
	end
	return result
end
local styleTicket=0
-- ===================== EXTRAS: SQUEEZE / MIRA =====================
local altOn={Speed12=false,Tawa=false,Q2020=false,Hotbar=false,Snow=false,Squeeze=false,Mochila=false,Slot1=false,ESP=false} -- estado das funções extras
local onAltChanged=nil
local altHandlers={}
local function setAlt(key,state)
	if altOn[key]==nil then return end
	altOn[key]=state
	if altHandlers[key] then altHandlers[key](state) end
	if onAltChanged then onAltChanged(key) end
end

-- ===================== SQUEEZE =====================
-- (script "squeeze" adaptado: sem botão/GUI própria, liga e desliga na aba ALT ou pela tecla C)
-- ao pular sem segurar W perto de uma quina baixa, dá o impulso pra cima
do
	local SQUEEZE_POWER=155
	local FORWARD_OOMPH=18
	local DETECTION_DIST=3.5
	local function canSqueeze()
		local character=player.Character
		local root=character and character:FindFirstChild("HumanoidRootPart")
		local hum=character and character:FindFirstChildOfClass("Humanoid")
		if not (root and hum) then return false end
		if UserInputService:IsKeyDown(Enum.KeyCode.W) then return false end
		local params=RaycastParams.new()
		params.FilterDescendantsInstances={character}
		local moveDir=hum.MoveDirection.Magnitude>0 and hum.MoveDirection or root.CFrame.LookVector
		local base=CFrame.new(Vector3.zero,moveDir)
		local checkDirections={
			moveDir,
			(base*CFrame.Angles(0,math.rad(45),0)).LookVector,
			(base*CFrame.Angles(0,math.rad(-45),0)).LookVector,
		}
		for _,dir in ipairs(checkDirections) do
			local res=workspace:Raycast(root.Position,dir*DETECTION_DIST,params)
			if res then
				local topRes=workspace:Raycast(root.Position+Vector3.new(0,5,0),dir*DETECTION_DIST,params)
				if not topRes then return true,dir,root,hum end
			end
		end
		return false
	end
	local function doSqueeze()
		if not altOn.Squeeze then return end
		local ok,direction,root,hum=canSqueeze()
		if not ok then return end
		for _,v in ipairs(root:GetChildren()) do
			if v:IsA("BodyVelocity") or v:IsA("BodyAngularVelocity") then v:Destroy() end
		end
		root.AssemblyLinearVelocity=Vector3.new(direction.X*FORWARD_OOMPH,SQUEEZE_POWER,direction.Z*FORWARD_OOMPH)
		hum:ChangeState(Enum.HumanoidStateType.Jumping)
	end
	track(UserInputService.JumpRequest:Connect(doSqueeze))
	track(UserInputService.InputBegan:Connect(function(input,processed)
		if processed then return end
		if input.KeyCode==Enum.KeyCode.C then setAlt("Squeeze",not altOn.Squeeze) end
	end))
end

-- ===================== LISTA DE MIRAS (usadas na aba CURSOR) =====================
local miraApi={
	DefaultImage="rbxassetid://79658449",
	Options={ -- Id = decal do Creator Store; o nome é o título da página dele
		{Key="Padrao",Name="Padrão",Id="79658449"},
		{Key="Little",Name="Little",Id="1827745864"},
		{Key="Cross1",Name="Crosshair 1",Id="4048495272"},
		{Key="Cross2",Name="Crosshair 2",Id="311756276"},
		{Key="Ponto",Name="Dot",Id="2943445535"},
		{Key="PontoVermelho",Name="Red dot",Id="240080272"},
		{Key="PontoVerde",Name="Green dot",Id="240080506"},
		{Key="CirculoGlow",Name="Glow circle",Id="10891594364"},
		{Key="Circulo",Name="Circle",Id="7527602679"},
		{Key="NeonRoxo",Name="Purple neon",Id="7527551524"},
		{Key="Ciano",Name="Cyan",Id="358650771"},
		{Key="Rosa",Name="Pink",Id="358650766"},
		{Key="Arcoiris",Name="Rainbow dot",Id="4000131509"},
		{Key="Vermelha",Name="Red",Id="6480864794"},
		{Key="Zoom",Name="Zoom",Id="9720078113"},
		{Key="Coracao",Name="Heart",Id="11754490336"},
		{Key="CoracaoPixel",Name="Pixel heart",Id="13034143275"},
		{Key="EstrelaRosa",Name="Pink star",Id="11719595129"},
		{Key="Gatinho",Name="Kitten",Id="5998624788"},
	},
}
-- ===================== MOCHILA ANTIGA + SLOT 1 (KNIFE/GUN) =====================
do
	local StarterGui=game:GetService("StarterGui")
	local BACKPACK=Enum.CoreGuiType.Backpack
	-- os ganchos só podem ser instalados uma vez por partida; quem liga/desliga é o campo Active
	local hookState=ENV.AngellMochilaHook
	if type(hookState)~="table" then
		hookState={Active=false,Installed=false}
		ENV.AngellMochilaHook=hookState
	end
	local old={On=false,Run=0,Conns={},Neutralized={},WasEnabled=true,LastReset=0}

	local function installHooks()
		if hookState.Installed then return end
		hookState.Installed=true
		local function wrap(f)
			local ok,nc=pcall(function() return newcclosure end)
			if ok and type(nc)=="function" then return nc(f) end
			return f
		end
		-- o jogo tenta desligar a mochila do Roblox: bloqueia só esse pedido (e só enquanto a MOCHILA ANTIGA estiver ligada)
		pcall(function()
			if hookmetamethod and getnamecallmethod then
				local original
				original=hookmetamethod(game,"__namecall",wrap(function(self,...)
					if hookState.Active and getnamecallmethod()=="SetCoreGuiEnabled" then
						local kind,enabled=...
						if kind==BACKPACK and enabled==false then return end
					end
					return original(self,...)
				end))
			end
		end)
		pcall(function()
			if hookfunction then
				local original
				original=hookfunction(StarterGui.SetCoreGuiEnabled,wrap(function(self,...)
					if hookState.Active then
						local kind,enabled=...
						if kind==BACKPACK and enabled==false then return end
					end
					return original(self,...)
				end))
			end
		end)
	end
	local function coreEnabled()
		local ok,value=pcall(function() return StarterGui:GetCoreGuiEnabled(BACKPACK) end)
		return ok and value==true
	end
	local function relight() pcall(function() StarterGui:SetCoreGuiEnabled(BACKPACK,true) end) end
	local function coreGui()
		local ok,gui=pcall(function() return game:GetService("CoreGui"):FindFirstChild("RobloxGui") end)
		if ok then return gui end
		return nil
	end
	local function isGameBackpack(o)
		return o:IsA("ScreenGui") and string.find(string.lower(o.Name),"backpack",1,true)~=nil
	end
	-- mochila própria do jogo: desliga (guarda o que desligou pra religar quando a função for desligada)
	local function neutralize(screen)
		if old.Neutralized[screen] then return end
		local record={Enabled=screen.Enabled,Scripts={}}
		old.Neutralized[screen]=record
		local run=old.Run
		task.spawn(function()
			task.wait(0.5)
			if not (old.On and old.Run==run and screen.Parent) then return end
			for _,o in ipairs(screen:GetDescendants()) do
				if o:IsA("LocalScript") and not o.Disabled then
					record.Scripts[#record.Scripts+1]=o
					pcall(function() o.Disabled=true end)
				end
			end
			pcall(function() screen.Enabled=false end)
		end)
	end
	-- a tecla ' (ABNT2) abre e fecha a mochila: manda a tecla ` (a do Roblox) por baixo dos panos
	local function pressBackquote()
		pcall(function()
			local vim=game:GetService("VirtualInputManager")
			vim:SendKeyEvent(true,Enum.KeyCode.Backquote,false,game)
			task.wait()
			vim:SendKeyEvent(false,Enum.KeyCode.Backquote,false,game)
		end)
	end
	local function keepAlive(run)
		local lastDeep=0
		while old.On and old.Run==run and SESSION.Alive do
			if not coreEnabled() then relight() end
			local now=os.clock()
			if now-lastDeep>=0.25 then
				lastDeep=now
				pcall(function()
					local gui=coreGui()
					local frame=gui and gui:FindFirstChild("Backpack")
					if not frame then return end
					if not frame.Visible then frame.Visible=true end
					if now-old.LastReset<3 then return end -- no máximo um reinício a cada 3s (evita a mochila piscando)
					local backpack=player:FindFirstChildOfClass("Backpack")
					local hotbar=frame:FindFirstChild("Hotbar")
					if not (backpack and hotbar) then return end
					local hasTool=false
					for _,o in ipairs(backpack:GetChildren()) do
						if o:IsA("Tool") then hasTool=true break end
					end
					if not hasTool then return end
					for _,f in ipairs(hotbar:GetChildren()) do
						if f:IsA("GuiObject") and f.Visible then return end
					end
					-- tem item mas a barra está vazia: reinicia a mochila (o bloqueio sai do caminho por um instante)
					old.LastReset=now
					hookState.Active=false
					pcall(function() StarterGui:SetCoreGuiEnabled(BACKPACK,false) end)
					task.wait()
					pcall(function() StarterGui:SetCoreGuiEnabled(BACKPACK,true) end)
					hookState.Active=old.On
				end)
			end
			task.wait()
		end
	end
	local function enableOld()
		if old.On then return end
		old.On=true
		old.Run=old.Run+1
		local run=old.Run
		old.WasEnabled=coreEnabled()
		hookState.Active=true
		installHooks()
		relight()
		local function monitor(backpack)
			local function later(child)
				if old.On and child:IsA("Tool") then task.delay(0.5,function() if old.On then relight() end end) end
			end
			old.Conns[#old.Conns+1]=backpack.ChildAdded:Connect(later)
			old.Conns[#old.Conns+1]=backpack.ChildRemoved:Connect(later)
		end
		local backpack=player:FindFirstChildOfClass("Backpack")
		if backpack then monitor(backpack) end
		old.Conns[#old.Conns+1]=player.ChildAdded:Connect(function(child)
			if old.On and child:IsA("Backpack") then
				monitor(child)
				relight()
			end
		end)
		old.Conns[#old.Conns+1]=player.CharacterAdded:Connect(function()
			task.delay(1,function() if old.On then relight() end end)
		end)
		for _,o in ipairs(PlayerGui:GetChildren()) do
			if isGameBackpack(o) then neutralize(o) end
		end
		old.Conns[#old.Conns+1]=PlayerGui.ChildAdded:Connect(function(o)
			if old.On and isGameBackpack(o) then neutralize(o) end
		end)
		old.Conns[#old.Conns+1]=UserInputService.InputBegan:Connect(function(input)
			if not old.On or input.KeyCode~=Enum.KeyCode.Quote then return end
			if UserInputService:GetFocusedTextBox() then return end
			pressBackquote()
		end)
		task.spawn(keepAlive,run)
	end
	local function disableOld()
		if not old.On then return end
		old.On=false
		old.Run=old.Run+1
		hookState.Active=false
		for _,c in ipairs(old.Conns) do pcall(function() c:Disconnect() end) end
		old.Conns={}
		for screen,record in pairs(old.Neutralized) do
			for _,script in ipairs(record.Scripts) do pcall(function() script.Disabled=false end) end
			pcall(function() screen.Enabled=record.Enabled end)
		end
		old.Neutralized={}
		if not old.WasEnabled then pcall(function() StarterGui:SetCoreGuiEnabled(BACKPACK,false) end) end
	end
	altHandlers.Mochila=function(on) if on then enableOld() else disableOld() end end

	-- ---------- SLOT 1: só Knife ou Gun ----------
	-- a barra do Roblox põe cada item no primeiro espaço livre, então pra deixar a Knife/Gun no slot 1 tira todos
	-- os itens da mochila e devolve na ordem certa (arma primeiro). Só mexe quando chega item novo, e nunca com algo na mão.
	local slot={On=false,Run=0,Conns={},Known=setmetatable({},{__mode="k"}),Busy=false,Attempting=false,Scheduled=false}
	local function isWeapon(tool)
		local name=string.lower(tool.Name)
		return name=="knife" or name=="gun"
	end
	local function toolsIn(container)
		local list={}
		for _,o in ipairs(container:GetChildren()) do
			if o:IsA("Tool") then list[#list+1]=o end
		end
		return list
	end
	local function planOrder(tools)
		if #tools<2 then return nil end
		local hasWeapon=false
		for _,t in ipairs(tools) do
			if isWeapon(t) then hasWeapon=true break end
		end
		if not hasWeapon or isWeapon(tools[1]) then return nil end
		local ordered={}
		for _,t in ipairs(tools) do
			if isWeapon(t) then ordered[#ordered+1]=t end
		end
		for _,t in ipairs(tools) do
			if not isWeapon(t) then ordered[#ordered+1]=t end
		end
		return ordered
	end
	-- true = nada mais a fazer; false = tentar de novo daqui a pouco (segurando um item, ainda sem mochila...)
	local function sortNow()
		if slot.Busy then return false end
		local character=player.Character
		local backpack=player:FindFirstChildOfClass("Backpack")
		if not (character and backpack) then return false end
		if #toolsIn(character)>0 then return false end
		local ordered=planOrder(toolsIn(backpack))
		if not ordered then return true end
		slot.Busy=true
		pcall(function()
			for _,t in ipairs(ordered) do t.Parent=nil end
			task.wait()
		end)
		for _,t in ipairs(ordered) do pcall(function() t.Parent=backpack end) end
		task.wait(0.3)
		slot.Busy=false
		return true
	end
	local function attempt(run)
		if slot.Attempting then return end
		slot.Attempting=true
		for _=1,10 do
			if not (slot.On and slot.Run==run and SESSION.Alive) then break end
			local done=false
			local ok=pcall(function() done=sortNow() end)
			if ok and done then break end
			task.wait(1)
		end
		slot.Attempting=false
	end
	local function schedule()
		if slot.Scheduled or not slot.On then return end
		slot.Scheduled=true
		local run=slot.Run
		task.delay(0.35,function()
			slot.Scheduled=false
			if slot.On and slot.Run==run then attempt(run) end
		end)
	end
	local function watch(container)
		for _,o in ipairs(container:GetChildren()) do
			if o:IsA("Tool") then slot.Known[o]=true end
		end
		slot.Conns[#slot.Conns+1]=container.ChildAdded:Connect(function(o)
			if not slot.On or slot.Busy or not o:IsA("Tool") or slot.Known[o] then return end
			slot.Known[o]=true
			schedule()
		end)
	end
	local function enableSlot()
		if slot.On then return end
		slot.On=true
		slot.Run=slot.Run+1
		local backpack=player:FindFirstChildOfClass("Backpack")
		if backpack then watch(backpack) end
		if player.Character then watch(player.Character) end
		slot.Conns[#slot.Conns+1]=player.ChildAdded:Connect(function(child)
			if slot.On and child:IsA("Backpack") then
				watch(child)
				schedule()
			end
		end)
		slot.Conns[#slot.Conns+1]=player.CharacterAdded:Connect(function(character)
			watch(character)
			task.delay(1.5,schedule)
		end)
		schedule()
	end
	local function disableSlot()
		if not slot.On then return end
		slot.On=false
		slot.Run=slot.Run+1
		for _,c in ipairs(slot.Conns) do pcall(function() c:Disconnect() end) end
		slot.Conns={}
	end
	altHandlers.Slot1=function(on) if on then enableSlot() else disableSlot() end end
end

-- ===================== FAKE BOMB =====================
local BOMB_COLORS={
{Name="Normal",Dot=Color3.fromRGB(180,190,208)},
{Name="Pink",Color=Color3.fromRGB(255,105,180)},
{Name="Red",Color=Color3.fromRGB(210,35,35)},
{Name="Blue",Color=Color3.fromRGB(55,120,255)},
{Name="Purple",Color=Color3.fromRGB(145,60,220)},
{Name="Green",Color=Color3.fromRGB(45,195,95)},
{Name="White",Color=Color3.fromRGB(255,255,255)},
{Name="Rainbow",Rainbow=true},
}
local CURRENT_BOMB="Normal"
local bombRoots,bombOriginals={},{}
local onBombChanged=nil
local function cleanName(name) return (string.lower(name):gsub("[%s_%-]","")) end
local function isBombTool(o) return o:IsA("Tool") and string.find(cleanName(o.Name),"bomb",1,true)~=nil end
local function belongsToOther(o)
for _,other in ipairs(Players:GetPlayers()) do
if other~=player and other.Character and o:IsDescendantOf(other.Character) then return true end
end
return false
end
local function isPlacedBomb(o)
if not (o:IsA("Model") or o:IsA("BasePart")) then return false end
return string.find(cleanName(o.Name),"fakebomb",1,true)~=nil and not belongsToOther(o)
end
local function bombColor()
if CURRENT_BOMB=="Rainbow" then return Color3.fromHSV((os.clock()*0.2)%1,0.75,1) end
for _,item in ipairs(BOMB_COLORS) do if item.Name==CURRENT_BOMB then return item.Color end end
return nil
end
local function setBombProp(o,p,v)
pcall(function()
if not bombOriginals[o] then bombOriginals[o]={} end
if bombOriginals[o][p]==nil then bombOriginals[o][p]=o[p] end
o[p]=v
end)
end
local function paintBombObject(o)
local color=bombColor()
if not color then return end
if o:IsA("BasePart") then setBombProp(o,"Color",color) if o:IsA("MeshPart") then setBombProp(o,"TextureID","") end
elseif o:IsA("SpecialMesh") then setBombProp(o,"TextureId","")
elseif o:IsA("Decal") or o:IsA("Texture") then setBombProp(o,"Color3",color)
elseif o:IsA("SurfaceAppearance") then setBombProp(o,"Color",color)
elseif o:IsA("Beam") or o:IsA("Trail") or o:IsA("ParticleEmitter") then setBombProp(o,"Color",ColorSequence.new(color))
elseif o:IsA("Light") then setBombProp(o,"Color",color) end
end
local function paintBomb(root)
paintBombObject(root)
for _,o in ipairs(root:GetDescendants()) do paintBombObject(o) end
end
local function paintAllBombs()
for root in pairs(bombRoots) do
if root:IsDescendantOf(game) then paintBomb(root) else bombRoots[root]=nil end
end
end
local function setupBomb(root)
if bombRoots[root] or belongsToOther(root) then return end
bombRoots[root]=true
track(root.DescendantAdded:Connect(function(o) if CURRENT_BOMB~="Normal" then paintBombObject(o) end end))
if CURRENT_BOMB~="Normal" then paintBomb(root) end
if onBombChanged then onBombChanged() end
end
local function scanBombs(quick)
local function scan(container)
if not container then return end
for _,o in ipairs(container:GetChildren()) do if isBombTool(o) then setupBomb(o) end end
end
scan(player:FindFirstChild("Backpack"))
scan(player.Character)
if quick then return end
-- o mapa tem milhares de objetos: confere aos poucos, deixando passar um quadro de vez em quando, pra não travar o jogo
for index,o in ipairs(workspace:GetDescendants()) do
if isPlacedBomb(o) then setupBomb(o) end
if index%1500==0 then
RunService.Heartbeat:Wait()
if not SESSION.Alive then return end
end
end
end
local function restoreBombs()
for o,props in pairs(bombOriginals) do for p,v in pairs(props) do pcall(function() o[p]=v end) end end
bombOriginals={}
end
local function saveGunOriginal(o,p) if not originalGunProperties[o] then originalGunProperties[o]={} end if originalGunProperties[o][p]==nil then originalGunProperties[o][p]=o[p] end end
local function saveDisplayOriginal(o,p) if not originalDisplayTextures[o] then originalDisplayTextures[o]={} end if originalDisplayTextures[o][p]==nil then originalDisplayTextures[o][p]=o[p] end end
local function applyEffectColor(o)
if not o then return end
if not (o:IsA("Beam") or o:IsA("Trail")) then return end
saveGunOriginal(o,"Color")
if CURRENT_STYLE=="GhostScope" then saveGunOriginal(o,"Transparency") o.Color=ColorSequence.new(WHITE) o.Transparency=NumberSequence.new(0.5)
elseif CURRENT_STYLE=="VoidScope" then o.Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromRGB(255,255,255)),ColorSequenceKeypoint.new(0.5,Color3.fromRGB(170,170,170)),ColorSequenceKeypoint.new(1,Color3.fromRGB(0,0,0))})
elseif BEAM_COLOR then o.Color=ColorSequence.new(BEAM_COLOR) end
end
local function changeGunObject(o)
if not equippedGun then return end
if equippedGun.Name~=GUN_TOOL_NAME then return end
if LUGER_STYLE then
if o:IsA("Beam") or o:IsA("Trail") then applyEffectColor(o) else lugerPaint(o,saveGunOriginal) end
return end
if CURRENT_STYLE=="GhostScope" then
if o:IsA("BasePart") then saveGunOriginal(o,"Color") saveGunOriginal(o,"Transparency") o.Color=WHITE o.Transparency=0.5 if o:IsA("MeshPart") then saveGunOriginal(o,"TextureID") o.TextureID="" end
elseif o:IsA("SpecialMesh") then saveGunOriginal(o,"TextureId") o.TextureId="" local parent=o.Parent if parent and parent:IsA("BasePart") then saveGunOriginal(parent,"Color") saveGunOriginal(parent,"Transparency") parent.Color=WHITE parent.Transparency=0.5 end
elseif o:IsA("Decal") or o:IsA("Texture") then saveGunOriginal(o,"Transparency") o.Transparency=1
elseif o:IsA("Beam") or o:IsA("Trail") then saveGunOriginal(o,"Color") saveGunOriginal(o,"Transparency") o.Color=ColorSequence.new(WHITE) o.Transparency=NumberSequence.new(0.5) end
return end
if o:IsA("MeshPart") then saveGunOriginal(o,"TextureID") o.TextureID=TEXTURE_ID
elseif o:IsA("SpecialMesh") then saveGunOriginal(o,"TextureId") o.TextureId=TEXTURE_ID
elseif o:IsA("Decal") or o:IsA("Texture") then saveGunOriginal(o,"Texture") o.Texture=TEXTURE_ID
elseif o:IsA("Beam") or o:IsA("Trail") then applyEffectColor(o) end
end
local function applyStyleToGun(tool)
if not tool then return end
if not tool:IsA("Tool") then return end
if tool.Name~=GUN_TOOL_NAME then return end
equippedGun=tool
if LUGER_STYLE then
for _,o in ipairs(tool:GetDescendants()) do changeGunObject(o) end
return end
for _,o in ipairs(tool:GetDescendants()) do
if CURRENT_STYLE=="GhostScope" then
if o:IsA("BasePart") or o:IsA("SpecialMesh") or o:IsA("Decal") or o:IsA("Texture") or o:IsA("Beam") or o:IsA("Trail") then changeGunObject(o) end
elseif o:IsA("MeshPart") or o:IsA("SpecialMesh") or o:IsA("Decal") or o:IsA("Texture") then changeGunObject(o)
elseif o:IsA("Beam") or o:IsA("Trail") then applyEffectColor(o) end
end
end
local function restoreGun(tool)
if not tool then return end
if equippedGun==tool then equippedGun=nil end
for o,props in pairs(originalGunProperties) do if o and o.Parent then for p,v in pairs(props) do pcall(function() o[p]=v end) end end end
originalGunProperties={}
end
local function restoreDisplay()
for o,props in pairs(originalDisplayTextures) do if o and o.Parent then for p,v in pairs(props) do pcall(function() o[p]=v end) end end end
originalDisplayTextures={}
selectedGunDisplay=nil
end
local function getObjectPosition(o)
if o:IsA("BasePart") then return o.Position end
if o:IsA("Model") then local p=o.PrimaryPart or o:FindFirstChildWhichIsA("BasePart",true) if p then return p.Position end end
if o:IsA("Tool") then local h=o:FindFirstChild("Handle",true) if h and h:IsA("BasePart") then return h.Position end end
return nil
end
local function findNearestGunDisplay()
local character=player.Character
local root=character and character:FindFirstChild("HumanoidRootPart")
if not root then return nil end
local nearest,nearestDistance=nil,math.huge
for _,o in ipairs(workspace:GetDescendants()) do
if o.Name==TARGET_NAME then
local pos=getObjectPosition(o)
if pos then local d=(pos-root.Position).Magnitude if d<nearestDistance then nearestDistance=d nearest=o end end
end
end
return nearest
end
local function changeDisplayTextures(root)
if not root or not root.Parent then return end
local function change(o,p,v) pcall(function() saveDisplayOriginal(o,p) o[p]=v end) end
if LUGER_STYLE then
local function paint(o)
if o:IsA("Beam") or o:IsA("Trail") then if BEAM_COLOR then change(o,"Color",ColorSequence.new(BEAM_COLOR)) end
else pcall(lugerPaint,o,saveDisplayOriginal) end
end
paint(root)
for _,o in ipairs(root:GetDescendants()) do paint(o) end
return end
if CURRENT_STYLE=="GhostScope" then
local function ghostObject(o)
if o:IsA("BasePart") then change(o,"Color",WHITE) change(o,"Transparency",0.5) if o:IsA("MeshPart") then change(o,"TextureID","") end
elseif o:IsA("SpecialMesh") then change(o,"TextureId","") local p=o.Parent if p and p:IsA("BasePart") then change(p,"Color",WHITE) change(p,"Transparency",0.5) end
elseif o:IsA("Decal") or o:IsA("Texture") then change(o,"Transparency",1)
elseif o:IsA("Beam") or o:IsA("Trail") then change(o,"Color",ColorSequence.new(WHITE)) change(o,"Transparency",NumberSequence.new(0.5)) end
end
ghostObject(root)
for _,o in ipairs(root:GetDescendants()) do ghostObject(o) end
return end
if not TEXTURE_ID then return end
local function changeTexture(o)
if o:IsA("MeshPart") then change(o,"TextureID",TEXTURE_ID)
elseif o:IsA("SpecialMesh") then change(o,"TextureId",TEXTURE_ID)
elseif o:IsA("Decal") or o:IsA("Texture") then change(o,"Texture",TEXTURE_ID) end
end
changeTexture(root)
for _,o in ipairs(root:GetDescendants()) do changeTexture(o) end
end
for _,oldName in ipairs({"MatrixVoidPanel","AngellPanel"}) do local old=PlayerGui:FindFirstChild(oldName) if old then old:Destroy() end end

boot.Step(0.45)
if not SESSION.Alive then return end
-- ===================== UI (by Angell) =====================
local WIDTH,HEIGHT=280,412
local INK=Color3.fromRGB(52,62,112)
local INK_SOFT=Color3.fromRGB(116,126,174)
local SKY=Color3.fromRGB(184,220,255)
local LAVENDER=Color3.fromRGB(232,220,255)
local BLUSH=Color3.fromRGB(255,228,242)
local ACCENT=Color3.fromRGB(139,128,255)
local HALO=Color3.fromRGB(255,205,90)
local CARD=Color3.fromRGB(254,254,254) -- fundo dos cartões (quase branco de propósito, pra não se confundir com bolinhas brancas)
local LINE=Color3.fromRGB(255,255,255) -- contornos
local HOVER=Color3.fromRGB(255,170,195) -- cor ao passar o mouse / apertar

local STYLE_INFO={
	Normal={Label="Normal",Dot=Color3.fromRGB(180,190,208)},
	RedScope={Label="Red Scope",Dot=RED_BEAM_COLOR},
	BlueScope={Label="Blue Scope",Dot=BLUE_BEAM_COLOR},
	Purple={Label="Purple",Dot=PURPLE_BEAM_COLOR},
	VoidScope={Label="Void Scope",Dot=WHITE,Fade=Color3.fromRGB(0,0,0)},
	Rosescope={Label="Rose Scope",Dot=ROSESCOPE_BEAM_COLOR},
	WhiteScope={Label="White Scope",Dot=WHITE},
	GhostScope={Label="Ghost Scope",Dot=WHITE,Alpha=0.6},
	BubbleGumScope={Label="BubbleGum Scope",Dot=BUBBLEGUM_BEAM_COLOR},
	LightBlueScope={Label="LightBlue Scope",Dot=LIGHTBLUE_BEAM_COLOR},
	IceScope={Label="Ice Scope",Dot=ICE_BEAM_COLOR},
	PusheenScope={Label="Pusheen Scope",Dot=PUSHEEN_BEAM_COLOR},
	LionScope={Label="Lion Scope",Dot=LION_BEAM_COLOR},
	ThankScope={Label="Thank Scope",Dot=WHITE},
}
for _,l in ipairs(LUGER_LIST) do STYLE_INFO[l[1]]={Label=l[2],Dot=l[7] or l[3],Rainbow=l[5] or nil} end
for _,entry in ipairs(NEW_SCOPES) do STYLE_INFO[entry[1]]={Label=entry[2],Dot=entry[4]} end

local function create(className,props,children)
	local object=Instance.new(className)
	local parent=props.Parent
	props.Parent=nil
	for key,value in pairs(props) do object[key]=value end
	for _,child in ipairs(children or {}) do child.Parent=object end
	object.Parent=parent
	return object
end
local function corner(radius) return create("UICorner",{CornerRadius=radius or UDim.new(0,12)}) end
local function stroke(color,thickness,transparency)
	return create("UIStroke",{Color=color,Thickness=thickness,Transparency=transparency or 0,ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
end
local function gradient(rotation,a,b,c)
	local keys={ColorSequenceKeypoint.new(0,a),ColorSequenceKeypoint.new(1,b)}
	if c then keys={ColorSequenceKeypoint.new(0,a),ColorSequenceKeypoint.new(0.5,b),ColorSequenceKeypoint.new(1,c)} end
	return create("UIGradient",{Rotation=rotation,Color=ColorSequence.new(keys)})
end
local function label(props)
	props.BackgroundTransparency=1
	props.Font=props.Font or Enum.Font.FredokaOne
	props.TextColor3=props.TextColor3 or INK
	return create("TextLabel",props)
end
local function tween(object,duration,goal,easing)
	local t=TweenService:Create(object,TweenInfo.new(duration,easing or Enum.EasingStyle.Quad,Enum.EasingDirection.Out),goal)
	t:Play()
	return t
end

local camera=workspace.CurrentCamera
local fitScale=1
if camera then fitScale=math.clamp((camera.ViewportSize.Y-30)/HEIGHT,0.65,1) end
if SESSION.Mobile then fitScale=math.clamp(((camera and camera.ViewportSize.Y or 400)*0.72)/HEIGHT,0.5,0.75) end

local screenGui=create("ScreenGui",{Name="AngellPanel",ResetOnSpawn=false,IgnoreGuiInset=true,ZIndexBehavior=Enum.ZIndexBehavior.Sibling,Parent=PlayerGui})
SESSION.Cleanup=function() if N4T then pcall(N4T.shutdown) end pcall(function() screenGui:Destroy() end) end -- provisória (a completa entra no fim do script)

local mainScale=create("UIScale",{Scale=fitScale})
local mainFrame=create("Frame",{
	Size=UDim2.fromOffset(WIDTH,HEIGHT),AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromScale(0.5,0.5),
	BackgroundColor3=WHITE,BackgroundTransparency=0.06,BorderSizePixel=0,Active=true,Parent=screenGui,
},{corner(UDim.new(0,22)),stroke(LINE,3),gradient(120,SKY,LAVENDER,BLUSH),mainScale})

-- cabeçalho
local titleBar=create("Frame",{Size=UDim2.new(1,0,0,62),BackgroundTransparency=1,Active=true,Parent=mainFrame})
local avatar=create("Frame",{Size=UDim2.fromOffset(36,36),Position=UDim2.fromOffset(14,18),BackgroundColor3=CARD,BorderSizePixel=0,Parent=titleBar},{corner(UDim.new(1,0)),stroke(ACCENT,1.5,0.5)})
label({Size=UDim2.fromScale(1,1),Text="★",TextSize=22,TextColor3=ACCENT,Parent=avatar})
label({Size=UDim2.new(1,-104,0,22),Position=UDim2.fromOffset(60,15),Text="Angell",TextSize=22,TextXAlignment=Enum.TextXAlignment.Left,Parent=titleBar})
label({Size=UDim2.new(1,-104,0,14),Position=UDim2.fromOffset(60,38),Text="painel",Font=Enum.Font.GothamMedium,TextSize=11,TextColor3=INK_SOFT,TextXAlignment=Enum.TextXAlignment.Left,Parent=titleBar})
local minimizeBtn=create("TextButton",{
	Size=UDim2.fromOffset(28,28),Position=UDim2.new(1,-42,0,18),BackgroundColor3=CARD,BackgroundTransparency=0.2,
	Text="–",Font=Enum.Font.FredokaOne,TextSize=18,TextColor3=INK,AutoButtonColor=false,BorderSizePixel=0,Parent=titleBar,
},{corner(UDim.new(1,0))})
minimizeBtn.MouseEnter:Connect(function() tween(minimizeBtn,0.15,{BackgroundColor3=HOVER,BackgroundTransparency=0}) end)
minimizeBtn.MouseLeave:Connect(function() tween(minimizeBtn,0.15,{BackgroundColor3=CARD,BackgroundTransparency=0.2}) end)

-- estilo selecionado
local statusPill=create("Frame",{Size=UDim2.new(1,-28,0,34),Position=UDim2.fromOffset(14,68),BackgroundColor3=CARD,BackgroundTransparency=0.3,BorderSizePixel=0,Parent=mainFrame},{corner(UDim.new(1,0))})
label({Size=UDim2.new(0.4,0,1,0),Position=UDim2.fromOffset(14,0),Text="SELECTED",Font=Enum.Font.GothamBold,TextSize=10,TextColor3=INK_SOFT,TextXAlignment=Enum.TextXAlignment.Left,Parent=statusPill})
local status=label({Size=UDim2.new(0.6,-14,1,0),Position=UDim2.new(0.4,0,0,0),Text="Normal",TextSize=14,TextXAlignment=Enum.TextXAlignment.Right,Parent=statusPill})

-- abas (barra rolável: setas, roda do mouse e arrastar no touch)
local tabBar=create("ScrollingFrame",{
	Name="Tabs",Size=UDim2.new(1,-56,0,30),Position=UDim2.fromOffset(28,110),BackgroundTransparency=1,BorderSizePixel=0,
	ScrollBarThickness=0,ScrollingDirection=Enum.ScrollingDirection.X,CanvasSize=UDim2.new(),AutomaticCanvasSize=Enum.AutomaticSize.X,
	ElasticBehavior=Enum.ElasticBehavior.Never,Parent=mainFrame,
},{
	create("UIListLayout",{FillDirection=Enum.FillDirection.Horizontal,Padding=UDim.new(0,6),SortOrder=Enum.SortOrder.LayoutOrder,VerticalAlignment=Enum.VerticalAlignment.Center}),
	create("UIPadding",{PaddingLeft=UDim.new(0,2),PaddingRight=UDim.new(0,2)}),
})
local function arrowButton(text,position)
	return create("TextButton",{Size=UDim2.fromOffset(20,28),Position=position,Text=text,Font=Enum.Font.FredokaOne,TextSize=20,TextColor3=INK,BackgroundColor3=CARD,BackgroundTransparency=0.45,AutoButtonColor=false,BorderSizePixel=0,Parent=mainFrame},{corner(UDim.new(1,0)),stroke(LINE,1.5)})
end
local tabLeft=arrowButton("‹",UDim2.fromOffset(6,111))
local tabRight=arrowButton("›",UDim2.new(1,-26,0,111))
tabLeft.MouseButton1Click:Connect(function() tween(tabBar,0.2,{CanvasPosition=Vector2.new(math.max(0,tabBar.CanvasPosition.X-110),0)}) end)
tabRight.MouseButton1Click:Connect(function() tween(tabBar,0.2,{CanvasPosition=Vector2.new(tabBar.CanvasPosition.X+110,0)}) end)
local tabButtons,pages,tabCount={},{},0
local showTab
local function registerTab(key,title,page)
	tabCount=tabCount+1
	pages[key]=page
	local button=create("TextButton",{
		Name=key,LayoutOrder=tabCount,Size=UDim2.fromOffset(0,28),AutomaticSize=Enum.AutomaticSize.X,Text=title,Font=Enum.Font.FredokaOne,TextSize=12,
		TextColor3=INK,BackgroundColor3=CARD,BackgroundTransparency=0.55,AutoButtonColor=false,BorderSizePixel=0,Parent=tabBar,
	},{corner(UDim.new(1,0)),stroke(LINE,1.5),create("UIPadding",{PaddingLeft=UDim.new(0,12),PaddingRight=UDim.new(0,12)})})
	tabButtons[key]=button
	button.MouseButton1Click:Connect(function() showTab(key) end)
end

-- grades de skins
local function makeGrid(parent,size,position,cellHeight)
	return create("ScrollingFrame",{
		Size=size,Position=position,BackgroundTransparency=1,BorderSizePixel=0,
		ScrollBarThickness=3,ScrollBarImageColor3=ACCENT,ScrollingDirection=Enum.ScrollingDirection.Y,
		CanvasSize=UDim2.new(),AutomaticCanvasSize=Enum.AutomaticSize.Y,Parent=parent,
	},{
		create("UIGridLayout",{CellSize=UDim2.fromOffset(119,cellHeight),CellPadding=UDim2.fromOffset(8,8),SortOrder=Enum.SortOrder.LayoutOrder}),
		create("UIPadding",{PaddingTop=UDim.new(0,3),PaddingBottom=UDim.new(0,3),PaddingLeft=UDim.new(0,3),PaddingRight=UDim.new(0,3)}),
	})
end
local scopeGrid=makeGrid(mainFrame,UDim2.new(1,-24,0,240),UDim2.fromOffset(12,146),52)
local lugerPage=create("Frame",{Size=UDim2.new(1,0,0,240),Position=UDim2.fromOffset(0,146),BackgroundTransparency=1,Visible=false,Parent=mainFrame})
local lugerGrid=makeGrid(lugerPage,UDim2.new(1,-24,0,240),UDim2.fromOffset(12,0),44)

-- aba da fake bomb
local bombPage=create("Frame",{Size=UDim2.new(1,0,0,240),Position=UDim2.fromOffset(0,146),BackgroundTransparency=1,Visible=false,Parent=mainFrame})
local bombGrid=makeGrid(bombPage,UDim2.new(1,-24,0,240),UDim2.fromOffset(12,0),44)

registerTab("Scopes","SCOPES",scopeGrid)
registerTab("Luger","LUGER",lugerPage)
registerTab("Bomb","BOMB",bombPage)

-- o que era o HUB e a aba ALT: cada categoria virou uma aba do painel (Squeeze e Mira entraram nas categorias que combinam)
local mint=Color3.fromRGB(88,200,140)
local rows={}
local function updateRow(rowKey)
	local row=rows[rowKey]
	if not row then return end
	local on=row.IsOn()
	row.Status.Text=on and "ON" or "OFF"
	row.Status.TextColor3=on and ACCENT or INK_SOFT
	tween(row.Dot,0.15,{BackgroundColor3=on and mint or INK_SOFT})
	tween(row.Frame,0.18,{BackgroundTransparency=on and 0 or 0.4})
	tween(row.Stroke,0.18,{Color=on and ACCENT or LINE,Thickness=on and 2.5 or 1.5})
end
-- texto = função do HUB; {chave,título} = função extra (Squeeze, Mira, Mochila, Slot1, ESP)
local PANEL_TABS={
	{"Movimento","MOVIMENTO",{"SPEED OLD","SPEED COIL","GRAVITY COIL","2023 SHIFT","2024 SHIFT",{"Squeeze","SQUEEZE"},{"Tawa","SPEED TAWA (R)"},{"Speed12","SPEED 1.2 (G)"}},function(list) SESSION.MoveList=list end},
	{"Visual","VISUAL",{"2023 QUALITY","2023 XP","ANIM ANTIGA",{"Q2020","2020 QUALITY"},{"Hotbar","HOT BAR 2025"}}},
	{"Audio","AUDIO / CHAT",{"SOM DA ARMA","BALAO DE CHAT OLD","VOICE 2023"}},
	{"Extras","EXTRAS",{"CONFETE","TIRAR X DA GUN","ANTI INVALID",{"ESP","ESP DE PAPÉIS"},{"Snow","BOLA DE NEVE"}}},
	{"Mochila","MOCHILA",{{"Mochila","MOCHILA ANTIGA"},{"Slot1","SLOT 1: SÓ KNIFE / GUN"}}},
}
local function buildToggleTab(key,title,items,extra)
	local page=create("Frame",{Size=UDim2.new(1,0,0,240),Position=UDim2.fromOffset(0,146),BackgroundTransparency=1,Visible=false,Parent=mainFrame})
	local list=create("ScrollingFrame",{
		Size=UDim2.new(1,-24,0,234),Position=UDim2.fromOffset(12,4),BackgroundTransparency=1,BorderSizePixel=0,
		ScrollBarThickness=3,ScrollBarImageColor3=ACCENT,ScrollingDirection=Enum.ScrollingDirection.Y,CanvasSize=UDim2.new(),AutomaticCanvasSize=Enum.AutomaticSize.Y,Parent=page,
	},{
		create("UIListLayout",{Padding=UDim.new(0,6),SortOrder=Enum.SortOrder.LayoutOrder}),
		create("UIPadding",{PaddingTop=UDim.new(0,3),PaddingBottom=UDim.new(0,3),PaddingLeft=UDim.new(0,3),PaddingRight=UDim.new(0,3)}),
	})
	for index,item in ipairs(items) do
		local isExtra=type(item)=="table"
		local id=isExtra and item[1] or item
		local text=isExtra and item[2] or item
		if isExtra or N4T then
			local button=create("TextButton",{Name=id,LayoutOrder=index,Size=UDim2.new(1,0,0,40),Text="",BackgroundTransparency=1,BorderSizePixel=0,Parent=list})
			local rowStroke=stroke(LINE,1.5)
			local rowScale=create("UIScale",{})
			local card=create("Frame",{Size=UDim2.fromScale(1,1),AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromScale(0.5,0.5),BackgroundColor3=CARD,BackgroundTransparency=0.4,BorderSizePixel=0,Parent=button},{corner(UDim.new(0,14)),rowStroke,rowScale})
			local nameLabel=label({Size=UDim2.new(1,-96,1,0),Position=UDim2.fromOffset(14,0),Text=text,TextScaled=true,TextXAlignment=Enum.TextXAlignment.Left,Parent=card})
			create("UITextSizeConstraint",{MaxTextSize=13,Parent=nameLabel})
			local pill=create("Frame",{Size=UDim2.fromOffset(64,24),Position=UDim2.new(1,-74,0.5,-12),BackgroundColor3=CARD,BackgroundTransparency=0.2,BorderSizePixel=0,Parent=card},{corner(UDim.new(1,0))})
			local dot=create("Frame",{Size=UDim2.fromOffset(12,12),Position=UDim2.fromOffset(8,6),BackgroundColor3=INK_SOFT,BorderSizePixel=0,Parent=pill},{corner(UDim.new(1,0))})
			local statusLabel=label({Size=UDim2.fromOffset(34,24),Position=UDim2.new(1,-38,0,0),Text="OFF",TextSize=11,TextColor3=INK_SOFT,Parent=pill})
			rows[(isExtra and "alt:" or "hub:")..id]={Frame=card,Stroke=rowStroke,Dot=dot,Status=statusLabel,IsOn=function()
				if isExtra then return altOn[id]==true end
				return N4T.states[id]==true
			end}
			button.MouseEnter:Connect(function() tween(rowScale,0.12,{Scale=1.02}) end)
			button.MouseLeave:Connect(function() tween(rowScale,0.12,{Scale=1}) end)
			button.MouseButton1Click:Connect(function()
				rowScale.Scale=0.94
				tween(rowScale,0.25,{Scale=1},Enum.EasingStyle.Back)
				if isExtra then setAlt(id,not altOn[id]) else N4T.toggle(id) end
			end)
		end
	end
	if extra then extra(list) end
	if not N4T then
		label({Size=UDim2.new(1,-6,0,40),LayoutOrder=100,Text="as funções do HUB não carregaram — veja o console (F9)",Font=Enum.Font.GothamMedium,TextSize=12,TextColor3=INK_SOFT,TextWrapped=true,Parent=list})
	end
	registerTab(key,title,page)
end
for _,entry in ipairs(PANEL_TABS) do buildToggleTab(entry[1],entry[2],entry[3],entry[4]) end
if N4T then N4T.hooks.update=function(name) updateRow("hub:"..name) end end
onAltChanged=function(key)
	updateRow("alt:"..key)
end

-- ===================== ESP / ITENS / CURSOR =====================
;(function()
local Player,UIS,Debris=player,UserInputService,game:GetService("Debris")

-- ESP
local COLORS_ESP={ Innocent = Color3.fromRGB(0, 255, 80), Sheriff = Color3.fromRGB(0, 140, 255), Murderer = Color3.fromRGB(255, 45, 45) }
local function getRole(p)
    if p == Player then return nil end
    local char = p.Character
    local backpack = p:FindFirstChild("Backpack")
    local function hasTool(name) return (char and char:FindFirstChild(name)) or (backpack and backpack:FindFirstChild(name)) end
    if hasTool("Knife") then return "Murderer" end
    if hasTool("Gun") or hasTool("Revolver") then return "Sheriff" end
    return "Innocent"
end

local function clearESP()
	for _,p in ipairs(Players:GetPlayers()) do
		local hl=p.Character and p.Character:FindFirstChild("RoleESP")
		if hl then hl:Destroy() end
	end
end
local lastESP=0
altHandlers.ESP=function(on) if not on then clearESP() end end
track(RunService.Heartbeat:Connect(function()
	if not altOn.ESP or os.clock()-lastESP<0.2 then return end
	lastESP=os.clock()
	for _,p in ipairs(Players:GetPlayers()) do
		local char=p~=Player and p.Character
		if char then
			local hl=char:FindFirstChild("RoleESP") or create("Highlight",{Name="RoleESP",Adornee=char,DepthMode=Enum.HighlightDepthMode.AlwaysOnTop,FillTransparency=0.5,Parent=char})
			hl.FillColor=COLORS_ESP[getRole(p)]
			hl.OutlineColor=hl.FillColor
		end
	end
end))

-- ITENS
-- links externos: baixam e rodam código de fora, que pode mudar a qualquer momento. Só ligue (true) se confiar no autor.
local LINKS_EXTERNOS=true

local function giveCarpet()
if carpetTool and carpetTool.Parent then return end
local Camera=workspace.CurrentCamera
            local gearId = 402305186; local animId = "rbxassetid://855828754"
            local success, objects = pcall(function() return game:GetObjects("rbxassetid://" .. gearId) end)
            if success and objects and #objects > 0 then
                local tool = objects[1]
                carpetTool = tool
                for _, v in ipairs(tool:GetDescendants()) do if v:IsA("Script") or v:IsA("LocalScript") or v:IsA("ModuleScript") then v:Destroy() end end
                tool.TextureId = "rbxassetid://1014109561"
                local function setupHandle(t)
                    local handle = t:FindFirstChild("Handle")
                    if handle then
                        handle.Transparency = 0; local mesh = handle:FindFirstChildOfClass("SpecialMesh")
                        if not mesh then mesh = Instance.new("SpecialMesh"); mesh.Parent = handle end
                        mesh.MeshType = Enum.MeshType.FileMesh; mesh.MeshId = "rbxassetid://223079737"; mesh.TextureId = "rbxassetid://1014108463"; mesh.Scale = Vector3.new(1.4, 1.4, 1.4)
                    end
                end
                setupHandle(tool); tool.Parent = Player.Backpack
                local GRIP_DOC = CFrame.new(-1.47, 0.35, -1.65, 0, 0, -1, -1, 0, 0, 0, 1, 0); local GRIP_NGANG = CFrame.new(-1.5, 0.8, -1.65, -1, 0, 0, 0, 0, 1, 0, 1, 0)
                tool.Grip = GRIP_DOC; local equipped, isFlying = false, false; local FLY_SPEED = 70; local bodyVel, bodyGyro, lastTrailPos, currentAnimTrack
                local GoldenColors = {Color3.fromRGB(255, 240, 100), Color3.fromRGB(255, 223, 0), Color3.fromRGB(255, 215, 0), Color3.fromRGB(238, 201, 0), Color3.fromRGB(255, 230, 50)}
                local function createRainbow(fromPos, toPos)
                    local dist = (toPos - fromPos).Magnitude; if dist < 1 then return end; local mid = fromPos:Lerp(toPos, 0.5); local lookCF = CFrame.lookAt(mid, toPos); local model = Instance.new("Model"); model.Name = "GoldenTrail"
                    for i, color in ipairs(GoldenColors) do
                        local p = Instance.new("Part"); p.Size = Vector3.new(0.65, 0.5, dist + 2); p.Anchored = true; p.CanCollide = false; p.Material = Enum.Material.Neon; p.Color = color; p.Transparency = 0.02; p.CastShadow = false
                        p.CFrame = lookCF * CFrame.new((i - 3) * 0.65, -2.2, 0); local light = Instance.new("PointLight"); light.Color = color; light.Brightness = 15.0; light.Range = 18; light.Parent = p; p.Parent = model
                    end
                    model.Parent = workspace; Debris:AddItem(model, 1.5)
                end
                local function cleanupMovers() if bodyVel then bodyVel:Destroy() bodyVel = nil end; if bodyGyro then bodyGyro:Destroy() bodyGyro = nil end end
                local function stopAnimation() if currentAnimTrack then currentAnimTrack:Stop(); currentAnimTrack:Destroy(); currentAnimTrack = nil end end
                local function stopFlying()
                    isFlying = false; tool.Grip = GRIP_DOC; lastTrailPos = nil; cleanupMovers(); stopAnimation(); setupHandle(tool)
                    local char = Player.Character; if char then local humanoid = char:FindFirstChild("Humanoid"); if humanoid then humanoid.PlatformStand = false; humanoid.AutoRotate = true end end
                end
                local function startAnimation(humanoid)
                    stopAnimation(); local animator = humanoid:FindFirstChildOfClass("Animator") or humanoid:WaitForChild("Animator", 2)
                    if animator then local animObj = Instance.new("Animation"); animObj.AnimationId = animId; currentAnimTrack = animator:LoadAnimation(animObj); currentAnimTrack.Priority = Enum.AnimationPriority.Action; currentAnimTrack:Play() end
                end
                local function startFlying()
                    local char = Player.Character; if not char then return end; local hrp = char:FindFirstChild("HumanoidRootPart"); local humanoid = char:FindFirstChild("Humanoid"); if not hrp or not humanoid then return end
                    isFlying = true; tool.Grip = GRIP_NGANG; lastTrailPos = hrp.Position; setupHandle(tool); humanoid.PlatformStand = true; humanoid.AutoRotate = false; cleanupMovers(); startAnimation(humanoid)
                    bodyVel = Instance.new("BodyVelocity"); bodyVel.MaxForce = Vector3.new(math.huge, math.huge, math.huge); bodyVel.Velocity = Vector3.zero; bodyVel.Parent = hrp
                    bodyGyro = Instance.new("BodyGyro"); bodyGyro.MaxTorque = Vector3.new(math.huge, math.huge, math.huge); bodyGyro.P = 12000; bodyGyro.CFrame = hrp.CFrame; bodyGyro.Parent = hrp
                    hrp.AssemblyLinearVelocity = Vector3.new(0, 25, 0)
                end
                tool.Activated:Connect(function() if not equipped then return end; if isFlying then stopFlying() else startFlying() end end)
                tool.Equipped:Connect(function() equipped = true; tool.Grip = GRIP_DOC; setupHandle(tool) end)
                tool.Unequipped:Connect(function() equipped = false; stopFlying() end)
                local function onCharacterAdded(char) stopFlying(); local humanoid = char:WaitForChild("Humanoid", 5); if humanoid then humanoid.Died:Connect(stopFlying) end end
                if Player.Character then onCharacterAdded(Player.Character) end; track(Player.CharacterAdded:Connect(onCharacterAdded))
                local trailCooldown = 0
                track(RunService.RenderStepped:Connect(function(dt)
                    if not (equipped and isFlying and Player.Character) then return end
                    local hrp = Player.Character:FindFirstChild("HumanoidRootPart"); local humanoid = Player.Character:FindFirstChild("Humanoid"); if not hrp or not bodyVel or not bodyGyro then return end
                    local camCF = Camera.CFrame; bodyGyro.CFrame = camCF; local moveDir = Vector3.zero
                    if humanoid.MoveDirection.Magnitude > 0.05 then local localMove = camCF:VectorToObjectSpace(humanoid.MoveDirection); moveDir = Vector3.new(localMove.X, 0, localMove.Z) end
                    if UIS:IsKeyDown(Enum.KeyCode.Space) then moveDir = moveDir + Vector3.new(0, 1, 0) end
                    if UIS:IsKeyDown(Enum.KeyCode.LeftShift) then moveDir = moveDir + Vector3.new(0, -1, 0) end
                    if humanoid.MoveDirection.Magnitude <= 0.05 then
                        if UIS:IsKeyDown(Enum.KeyCode.W) then moveDir = moveDir + Vector3.new(0, 0, -1) end
                        if UIS:IsKeyDown(Enum.KeyCode.S) then moveDir = moveDir + Vector3.new(0, 0, 1) end
                        if UIS:IsKeyDown(Enum.KeyCode.A) then moveDir = moveDir + Vector3.new(-1, 0, 0) end
                        if UIS:IsKeyDown(Enum.KeyCode.D) then moveDir = moveDir + Vector3.new(1, 0, 0) end
                    end
                    if moveDir.Magnitude > 0 then
                        moveDir = moveDir.Unit; local flyVector = camCF.RightVector * moveDir.X + Vector3.new(0, 1, 0) * moveDir.Y + camCF.LookVector * -moveDir.Z; bodyVel.Velocity = flyVector * FLY_SPEED
                    else bodyVel.Velocity = Vector3.zero end
                    trailCooldown = trailCooldown - dt
                    if trailCooldown <= 0 then
                        trailCooldown = 0.05; local currentPos = hrp.Position
                        if lastTrailPos then local dist = (currentPos - lastTrailPos).Magnitude; if dist > 1.5 then createRainbow(lastTrailPos, currentPos); lastTrailPos = currentPos end
                        else lastTrailPos = currentPos end
                    end
                end))
            end

end
local bombStarted,carpetTool=false,nil
local function giveBomb()
local Mouse=Player:GetMouse()
            local Config = { Cooldown = 2, CanUse = true, JumpPower = 65 }
            local CurrentDroppedBomb = nil
            local function GetFuseBomb()
                local success, objects = pcall(function() return game:GetObjects("rbxassetid://11563251") end)
                if success and objects and objects[1] and objects[1]:IsA("Tool") then return objects[1] end
            end
            local function GiveBomb()
                local Tool = GetFuseBomb()
                if not Tool then return end
                Tool.Name = "Fake Bomb"; Tool.RequiresHandle = true; Tool.CanBeDropped = false; Tool.Grip = CFrame.new(0, -0.15, 0.1)
                for _, child in ipairs(Tool:GetDescendants()) do if child:IsA("Script") or child:IsA("LocalScript") then child:Destroy() end end
                local handle = Tool:FindFirstChild("Handle")
                if handle then
                    handle.Size = handle.Size * 0.6
                    for _, mesh in ipairs(handle:GetDescendants()) do if mesh:IsA("SpecialMesh") then mesh.Scale = mesh.Scale * 0.6 end end
                end
                Tool.Activated:Connect(function()
                    if not Config.CanUse then return end
                    local char = Player.Character; local hrp = char and char:FindFirstChild("HumanoidRootPart"); if not hrp then return end
                    Config.CanUse = false
                    hrp.AssemblyLinearVelocity = Vector3.new(hrp.AssemblyLinearVelocity.X, Config.JumpPower, hrp.AssemblyLinearVelocity.Z)
                    if CurrentDroppedBomb then CurrentDroppedBomb:Destroy() end
                    local d_handle = Tool:FindFirstChild("Handle")
                    if d_handle then
                        local bombClone = d_handle:Clone(); bombClone.Name = "DroppedFuseBomb"; bombClone.CFrame = hrp.CFrame * CFrame.new(0, -3.2, 0); bombClone.Parent = workspace; CurrentDroppedBomb = bombClone
                        Debris:AddItem(bombClone, 5)
                        local bv = Instance.new("BodyVelocity", bombClone); bv.MaxForce = Vector3.new(1e5, 1e5, 1e5); bv.Velocity = ((Mouse.Hit.Position - hrp.Position).Unit * 25) + Vector3.new(0, 10, 0); Debris:AddItem(bv, 0.1)
                    end
                    task.wait(Config.Cooldown); Config.CanUse = true
                end)
                Tool.Parent = Player.Backpack
            end
            GiveBomb()
            if not bombStarted then bombStarted=true track(Player.CharacterAdded:Connect(function() task.wait(1) GiveBomb() end)) end

end
local function giveDryer()
local Camera=workspace.CurrentCamera
            local HAIR_DRYER_ID = 11719016
            local success, tool = pcall(function() return game:GetObjects("rbxassetid://" .. HAIR_DRYER_ID)[1] end)
            if success and tool then
                tool.Name = "Hair Dryer"; tool.RequiresHandle = true; tool.CanBeDropped = false
                for _, child in ipairs(tool:GetDescendants()) do if child:IsA("Script") or child:IsA("LocalScript") then child:Destroy() end end
                tool.Parent = Player.Backpack; Player.Character.Humanoid:EquipTool(tool)
                local root = Player.Character:WaitForChild("HumanoidRootPart")
                local attachment = Instance.new("Attachment", root); local particles = Instance.new("ParticleEmitter", attachment)
                particles.Texture = "rbxassetid://241650934"; particles.Rate = 120; particles.Lifetime = NumberRange.new(1.5, 2.5); particles.Speed = NumberRange.new(10, 25)
                particles.SpreadAngle = Vector2.new(180, 180); particles.Color = ColorSequence.new(Color3.fromRGB(255, 255, 255)); particles.Enabled = false
                local canUse = true
                tool.Activated:Connect(function()
                    if not canUse then return end; canUse = false; particles.Enabled = true
                    local bv = Instance.new("BodyVelocity", root); local backwardDir = -Vector3.new(Camera.CFrame.LookVector.X, 0, Camera.CFrame.LookVector.Z).Unit
                    bv.Velocity = Vector3.new(backwardDir.X * 45, 25, backwardDir.Z * 45); bv.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
                    Debris:AddItem(bv, 0.9); task.delay(1.5, function() particles.Enabled = false end); task.wait(1); canUse = true
                end)
            end

end

local function newPage(key,title)
	local page=create("Frame",{Size=UDim2.new(1,0,0,240),Position=UDim2.fromOffset(0,146),BackgroundTransparency=1,Visible=false,Parent=mainFrame})
	local list=create("ScrollingFrame",{Size=UDim2.new(1,-24,0,234),Position=UDim2.fromOffset(12,4),BackgroundTransparency=1,BorderSizePixel=0,ScrollBarThickness=3,ScrollBarImageColor3=ACCENT,ScrollingDirection=Enum.ScrollingDirection.Y,CanvasSize=UDim2.new(),AutomaticCanvasSize=Enum.AutomaticSize.Y,Parent=page})
	registerTab(key,title,page)
	return list
end
local function button(parent,props)
	props.Font=Enum.Font.FredokaOne props.TextSize=13 props.TextColor3=INK
	props.BackgroundColor3=CARD props.BackgroundTransparency=0.25 props.BorderSizePixel=0 props.Parent=parent
	return create("TextButton",props,{corner(),stroke(LINE,1.5)})
end

local items=newPage("Itens","ITENS")
create("UIListLayout",{Padding=UDim.new(0,6),SortOrder=Enum.SortOrder.LayoutOrder,Parent=items})
create("UIPadding",{PaddingTop=UDim.new(0,3),PaddingLeft=UDim.new(0,3),PaddingRight=UDim.new(0,3),Parent=items})
local function countTools()
	local n=0
	for _,box in ipairs({player:FindFirstChild("Backpack"),player.Character}) do
		for _,o in ipairs(box:GetChildren()) do if o:IsA("Tool") then n=n+1 end end
	end
	return n
end
local function item(order,name,give)
	local b=button(items,{LayoutOrder=order,Size=UDim2.new(1,0,0,36),Text=name})
	local busy=false
	b.MouseButton1Click:Connect(function()
		if busy then return end
		busy=true
		local toolName=({["FAKE BOMB"]="Fake Bomb",["BLOW DRYER"]="Hair Dryer"})[name]
		local backpack=player:FindFirstChild("Backpack")
		if (toolName and backpack and backpack:FindFirstChild(toolName)) or (name=="GOLDEN CARPET" and carpetTool and carpetTool.Parent) then
			b.Text="você já tem"
		else
			local before=countTools()
			local ok=pcall(give)
			b.Text=ok and countTools()>before and "✓ "..name or "não deu: "..name
		end
		task.wait(1.5)
		b.Text=name
		busy=false
	end)
end
item(1,"GOLDEN CARPET",giveCarpet)
item(2,"FAKE BOMB",giveBomb)
item(3,"BLOW DRYER",giveDryer)
if LINKS_EXTERNOS then
	for index,entry in ipairs({
		{"DUAL GRAVITY COIL","SQkmjy25"},{"NONMAGIC CARPET","U1zk3Dqt"},{"DARK PEGASUS","MVITXPKt"},{"JETPACK","3I4B1Imu"},
	}) do
		item(3+index,entry[1],function() loadstring(game:HttpGet("https://pastefy.app/"..entry[2].."/raw"))() end)
	end
end

-- CURSOR (shift lock)
local allCursors={
    {Name="White", Id="rbxassetid://131843855435385"},
    {Name="Purple", Id="rbxassetid://105227484929270"},
    {Name="Dark Red", Id="rbxassetid://70807381747714"},
    {Name="Black", Id="rbxassetid://134411152875782"},
    {Name="Pink", Id="rbxassetid://101446374921049"},
    {Name="Blue", Id="rbxassetid://94640444703376"},
    {Name="Green", Id="rbxassetid://112063814299010"},
    {Name="Teal", Id="rbxassetid://105472303240225"},
    {Name="Hot Pink", Id="rbxassetid://120423063723029"},
    {Name="Red", Id="rbxassetid://93953005352303"},
    {Name="Mocha", Id="rbxassetid://123066282804999"},
    {Name="Cinnamoroll", Id="rbxassetid://130820173728340"},
    {Name="Blue Diamond", Id="rbxassetid://86867462006638"},
    {Name="Red Diamond", Id="rbxassetid://92104309771570"},
    {Name="Red Star", Id="rbxassetid://93839976680281"},
    {Name="Orange", Id="rbxassetid://132782590439670"},
    {Name="Kuromi", Id="rbxassetid://94422136876896"},
    {Name="Hello Kitty", Id="rbxassetid://124324922920553"},
    {Name="Hello Kitty Bow", Id="rbxassetid://120839586609926"},
    {Name="Apple Jack", Id="rbxassetid://105737560480211"},
    {Name="Chococat", Id="rbxthumb://type=Asset&id=118126832694865&w=150&h=150"},
    {Name="Star Perplexo", Id="rbxthumb://type=Asset&id=130225909042821&w=150&h=150"},
    {Name="White Star", Id="rbxthumb://type=Asset&id=91945747069689&w=150&h=150"},
    {Name="Teal Star", Id="rbxthumb://type=Asset&id=92452799913309&w=150&h=150"},
    {Name="Purple Bow", Id="rbxthumb://type=Asset&id=88548312898815&w=150&h=150"},
    {Name="Pompompurin", Id="rbxassetid://74655745935138"},
    {Name="Elii Blue Bow", Id="rbxassetid://111473814494633"},
    
    -- ✨ NOVOS CURSORES ADICIONADOS AQUI ✨
    {Name="PomPomPurin", Id="rbxassetid://127105881264603"},
    {Name="Keroppi", Id="rbxassetid://118668448332021"},
    {Name="Pusheen", Id="rbxassetid://137787092599949"},
    {Name="BratzMaru", Id="rbxassetid://75839170746675"},
    {Name="Pudding", Id="rbxassetid://110867449950229"}
}
local DefaultImages={"rbxasset://textures/MouseLockedCursor.png","rbxasset://textures/MouseLockedCursor@2x.png"}
-- dois escolhidos separados: o cursor (shift lock) e a mira (só com a Gun na mão)
local picks={cursor={size=32},mira={size=250}}
local editing="cursor" -- qual dos dois os botões - e + mudam
local found={} -- objeto -> aparência original
local function isLock(v)
	if not (v:IsA("ImageLabel") or v:IsA("ImageButton")) or v:IsDescendantOf(screenGui) then return false end
	if table.find(DefaultImages,v.Image) then return true end
	if not v:IsA("ImageLabel") then return false end -- não mexe no botão de ligar o shift
	local n=string.gsub(string.lower(v.Name),"[%s_%-]","")
	return string.find(n,"shiftlock")~=nil or string.find(n,"mouselock")~=nil
end
local overlayGui,overlay,savedIcon=nil,nil,nil
local function onScreen(v)
	while v do
		if v:IsA("GuiObject") and not v.Visible then return false end
		if v:IsA("LayerCollector") then return v.Enabled end
		v=v.Parent
	end
	return false
end
local function releaseIcon()
	if savedIcon~=nil then UserInputService.MouseIconEnabled=savedIcon savedIcon=nil end
end
local function remember(v)
	pcall(function()
		if not found[v] and isLock(v) then
			found[v]={Image=v.Image,Size=v.Size,ImageTransparency=v.ImageTransparency,BackgroundTransparency=v.BackgroundTransparency,ScaleType=v.ScaleType}
		end
	end)
end
local putBack
local function step()
	local character=player.Character
	local withGun=picks.mira.image~=nil and character~=nil and character:FindFirstChild("Gun")~=nil
	local active=(withGun and picks.mira) or (picks.cursor.image and picks.cursor) or nil
	local replaced=false
	for v,old in pairs(found) do
		if v.Parent then
			if active then
				pcall(function()
					v.Image=active.image
					v.Size=UDim2.fromOffset(active.size,active.size)
					v.ImageTransparency=active.size==0 and 1 or 0
					v.BackgroundTransparency=1
					v.ScaleType=Enum.ScaleType.Fit
				end)
				old.Changed=true
				if onScreen(v) then replaced=true end
			elseif old.Changed then
				old.Changed=false
				pcall(function()
					v.Image,v.Size,v.ScaleType=old.Image,old.Size,old.ScaleType
					v.ImageTransparency,v.BackgroundTransparency=old.ImageTransparency,old.BackgroundTransparency
				end)
			end
		end
	end
	-- a mira aparece sempre que está com a Gun; o cursor só com o mouse travado (shift lock)
	local show=active~=nil and not replaced and (withGun or UserInputService.MouseBehavior==Enum.MouseBehavior.LockCenter)
	overlay.Visible=show and active.size>0
	if not show then releaseIcon() return end
	if savedIcon==nil then savedIcon=UserInputService.MouseIconEnabled end
	UserInputService.MouseIconEnabled=false
	local pos=UserInputService:GetMouseLocation()
	overlay.Image=active.image
	overlay.Size=UDim2.fromOffset(active.size,active.size)
	overlay.Position=UDim2.fromOffset(pos.X,pos.Y)
end
local scanned=false
local function start()
	if not scanned then
		scanned=true
		for _,v in ipairs(game:GetDescendants()) do remember(v) end
		track(game.DescendantAdded:Connect(function(v)
			local ok,image=pcall(function() return v:IsA("ImageLabel") or v:IsA("ImageButton") end)
			if not (ok and image) then return end
			task.delay(1,function() if SESSION.Alive then remember(v) end end)
		end))
	end
	if not overlayGui then
		overlayGui=create("ScreenGui",{Name="AngellCursor",ResetOnSpawn=false,IgnoreGuiInset=true,DisplayOrder=999,Parent=PlayerGui})
		overlay=create("ImageLabel",{Name="AngellImage",AnchorPoint=Vector2.new(0.5,0.5),BackgroundTransparency=1,ScaleType=Enum.ScaleType.Fit,Visible=false,Parent=overlayGui})
		RunService:BindToRenderStep("AngellCursor",Enum.RenderPriority.Last.Value,step)
	end
end
local tickets={cursor=0,mira=0}
local function restore()
	for kind,selected in pairs(picks) do
		selected.image,selected.name=nil,nil
		tickets[kind]=tickets[kind]+1
	end
	pcall(function() RunService:UnbindFromRenderStep("AngellCursor") end)
	releaseIcon()
	if overlayGui then overlayGui:Destroy() overlayGui,overlay=nil,nil end
	for v,old in pairs(found) do
		if old.Changed then putBack(v) old.Changed=false end
	end
end
-- devolve a aparência original (a marca "Changed" é só nossa, não vai pro objeto)
putBack=function(v)
	for k,value in pairs(found[v]) do
		if k~="Changed" then pcall(function() v[k]=value end) end
	end
end
local previousCleanup=SESSION.Cleanup
SESSION.Cleanup=function() restore() if previousCleanup then previousCleanup() end end
SESSION.RestoreCursor=restore

local cursorList=newPage("Cursor","CURSOR")
local sizeRow=create("Frame",{Size=UDim2.new(1,-6,0,30),Position=UDim2.fromOffset(3,3),BackgroundTransparency=1,Parent=cursorList})
local minus=button(sizeRow,{Size=UDim2.fromOffset(34,30),Text="-"})
local sizeText=label({Size=UDim2.fromOffset(90,30),Position=UDim2.fromOffset(36,0),Text="tam. 32",TextSize=13,Parent=sizeRow})
local plus=button(sizeRow,{Size=UDim2.fromOffset(34,30),Position=UDim2.fromOffset(128,0),Text="+"})
local reset=button(sizeRow,{Size=UDim2.new(1,-168,1,0),Position=UDim2.fromOffset(168,0),Text="normal"})
local function showSize() sizeText.Text="tam. "..picks[editing].size end
local SAVE_FILE="Angell_cursor.json"
local function save()
	if not writefile then return end
	pcall(function()
		writefile(SAVE_FILE,game:GetService("HttpService"):JSONEncode({
			cursor={name=picks.cursor.name,size=picks.cursor.size},
			mira={name=picks.mira.name,size=picks.mira.size},
		}))
	end)
end
local function resize(d)
	local selected=picks[editing]
	selected.size=math.clamp(selected.size+d*(editing=="mira" and 10 or 4),0,400)
	showSize()
	save()
end
minus.MouseButton1Click:Connect(function() resize(-1) end)
plus.MouseButton1Click:Connect(function() resize(1) end)
reset.MouseButton1Click:Connect(function() restore() save() end)
local function pick(data)
	local kind=data.Mira and "mira" or "cursor"
	editing=kind
	tickets[kind]=tickets[kind]+1
	local mine=tickets[kind]
	picks[kind].name=data.Name
	showSize()
	save()
	task.spawn(function()
		local image=data.Image or data.Id
		if not data.Image and string.sub(data.Id,1,11)~="rbxthumb://" then
			local ok,result=pcall(resolveTexture,data.Id,true)
			if ok and result and result~=data.Id then image=result
			else image="rbxthumb://type=Asset&id="..string.match(data.Id,"%d+").."&w=420&h=420" end
		end
		if mine~=tickets[kind] or not SESSION.Alive then return end
		picks[kind].image=image
		start()
	end)
end
local function section(y,title,list)
	label({Size=UDim2.new(1,-6,0,14),Position=UDim2.fromOffset(3,y),Text=title,Font=Enum.Font.GothamBold,TextSize=10,TextColor3=INK_SOFT,TextXAlignment=Enum.TextXAlignment.Left,Parent=cursorList})
	local grid=create("Frame",{Size=UDim2.new(1,-6,0,0),Position=UDim2.fromOffset(3,y+18),BackgroundTransparency=1,Parent=cursorList},{create("UIGridLayout",{CellSize=UDim2.fromOffset(44,44),CellPadding=UDim2.fromOffset(6,6),SortOrder=Enum.SortOrder.LayoutOrder})})
	local height=math.ceil(#list/5)*50
	grid.Size=UDim2.new(1,-6,0,height)
	for index,data in ipairs(list) do
		local raw=string.match(data.Id,"id=(%d+)") or string.match(data.Id,"%d+")
		local b=create("ImageButton",{Name=data.Name,LayoutOrder=index,Image=data.Image or "rbxthumb://type=Asset&id="..raw.."&w=150&h=150",BackgroundColor3=CARD,BackgroundTransparency=0.25,ScaleType=Enum.ScaleType.Fit,Parent=grid},{corner()})
		b.MouseButton1Click:Connect(function() pick(data) end)
	end
	return y+18+height+4
end
local miras={}
for _,option in ipairs(miraApi.Options) do
	table.insert(miras,{Name=option.Name,Id="rbxassetid://"..option.Id,Mira=true,Image=option.Key=="Padrao" and miraApi.DefaultImage or nil})
end
section(section(40,"CURSORES",allCursors),"MIRAS (SÓ COM A GUN)",miras)
pcall(function() -- volta com os últimos usados
	if not (isfile and readfile and isfile(SAVE_FILE)) then return end
	local saved=game:GetService("HttpService"):JSONDecode(readfile(SAVE_FILE))
	for kind,list in pairs({cursor=allCursors,mira=miras}) do
		local entry=saved[kind]
		if type(entry)=="table" then
			if type(entry.size)=="number" then picks[kind].size=math.clamp(entry.size,0,400) end
			for _,data in ipairs(list) do
				if data.Name==entry.name then pick(data) break end
			end
		end
	end
	editing="cursor"
	showSize()
end)
end)()

-- ===================== SPEED TAWA / 2020 / HOT BAR / NEVE / EMOTES =====================
;(function()
local Lighting=game:GetService("Lighting")
local Debris=game:GetService("Debris")
local function disconnect(list)
	for _,c in ipairs(list) do pcall(function() c:Disconnect() end) end
	table.clear(list)
end
local function keep(list,c) table.insert(list,c) return track(c) end

-- SPEED TAWA (peso atrás do personagem + impulso ao virar andando de costas)
do
	local speed,cons,weight=0.3,{},nil
	local function remove() if weight then weight:Destroy() weight=nil end end
	local function deploy(char)
		remove()
		local root=char and char:WaitForChild("HumanoidRootPart",5)
		if not root or not altOn.Tawa then return end
		weight=create("Part",{Name="CoMWeight_Object",Size=Vector3.new(1,1,1),Transparency=1,CanCollide=false,CanQuery=false,CanTouch=false,CustomPhysicalProperties=PhysicalProperties.new(20.6,0.3,0.5)})
		weight.CFrame=root.CFrame
		create("Weld",{Part0=root,Part1=weight,C0=CFrame.new(0,0,5.2),Parent=weight})
		weight.Parent=char
	end
	altHandlers.Tawa=function(on)
		disconnect(cons)
		remove()
		if not on then return end
		task.spawn(deploy,player.Character)
		keep(cons,player.CharacterAdded:Connect(function(char) task.wait(0.1) deploy(char) end))
		local last,elapsed=workspace.CurrentCamera.CFrame.LookVector,0
		keep(cons,RunService.Heartbeat:Connect(function(dt)
			elapsed=elapsed+dt
			if elapsed<0.05 then return end
			local look=workspace.CurrentCamera.CFrame.LookVector
			local turn=(look-last).Magnitude/elapsed
			local step=elapsed
			last,elapsed=look,0
			local char=player.Character
			local root=char and char:FindFirstChild("HumanoidRootPart")
			local humanoid=char and char:FindFirstChildOfClass("Humanoid")
			if not (root and humanoid) then return end
			local move=humanoid.MoveDirection
			if move.Magnitude>=0.1 and move:Dot(look)<-0.35 and turn>8 then
				root:ApplyImpulse(move.Unit*(math.clamp(turn*1.8,0,90)*speed*step*55)*root.AssemblyMass)
			end
		end))
	end
	track(UserInputService.InputBegan:Connect(function(input,processed)
		if not processed and input.KeyCode==Enum.KeyCode.R then setAlt("Tawa",not altOn.Tawa) end
	end))

	local list=SESSION.MoveList
	if list then
		local row=create("Frame",{LayoutOrder=100,Size=UDim2.new(1,0,0,30),BackgroundTransparency=1,Parent=list})
		local function button(x,text)
			return create("TextButton",{Size=UDim2.fromOffset(34,30),Position=UDim2.new(x,x==1 and -34 or 0,0,0),Text=text,Font=Enum.Font.FredokaOne,TextSize=18,TextColor3=INK,BackgroundColor3=CARD,BackgroundTransparency=0.25,BorderSizePixel=0,Parent=row},{corner(),stroke(LINE,1.5)})
		end
		local minus,plus=button(0,"-"),button(1,"+")
		local text=label({Size=UDim2.new(1,-76,1,0),Position=UDim2.fromOffset(38,0),Text="força do tawa: 0.3",TextSize=13,Parent=row})
		local function change(d)
			speed=math.clamp(math.floor((speed+d)*10+0.5)/10,0,0.5)
			text.Text=string.format("força do tawa: %.1f",speed)
		end
		minus.MouseButton1Click:Connect(function() change(-0.1) end)
		plus.MouseButton1Click:Connect(function() change(0.1) end)
	end
end

-- 2020 QUALITY
do
	local cons,saved,effects,lights={},{},{},{}
	local props={"Technology","GlobalShadows","Brightness","ClockTime","ExposureCompensation","Ambient","OutdoorAmbient","FogStart","FogEnd","FogColor","EnvironmentDiffuseScale","EnvironmentSpecularScale","ColorShift_Top","ColorShift_Bottom"}
	local function isEffect(o) return o:IsA("Atmosphere") or o:IsA("BloomEffect") or o:IsA("SunRaysEffect") or o:IsA("ColorCorrectionEffect") or o:IsA("DepthOfFieldEffect") end
	local function stash(o) if isEffect(o) then effects[o]=true o.Parent=nil end end
	local function dim(o)
		if (o:IsA("PointLight") or o:IsA("SpotLight") or o:IsA("SurfaceLight")) and o.Enabled then lights[o]=true o.Enabled=false end
	end
	altHandlers.Q2020=function(on)
		disconnect(cons)
		if not on then
			for name,value in pairs(saved) do pcall(function() Lighting[name]=value end) end
			for o in pairs(effects) do pcall(function() o.Parent=Lighting end) end
			for o in pairs(lights) do pcall(function() o.Enabled=true end) end
			saved,effects,lights={},{},{}
			return
		end
		for _,name in ipairs(props) do pcall(function() saved[name]=Lighting[name] end) end
		for _,o in ipairs(Lighting:GetChildren()) do stash(o) end
		local gray=Color3.fromRGB(148,148,148)
		for name,value in pairs({Technology=Enum.Technology.Compatibility,GlobalShadows=false,Brightness=2.12,ClockTime=14,ExposureCompensation=0,Ambient=gray,OutdoorAmbient=gray,FogStart=100000,FogEnd=100000,FogColor=Color3.new(1,1,1),EnvironmentDiffuseScale=0,EnvironmentSpecularScale=0,ColorShift_Top=Color3.new(),ColorShift_Bottom=Color3.new()}) do
			pcall(function() Lighting[name]=value end)
		end
		for _,o in ipairs(workspace:GetDescendants()) do dim(o) end
		keep(cons,Lighting.ChildAdded:Connect(function(o) task.defer(stash,o) end))
		keep(cons,workspace.DescendantAdded:Connect(dim))
	end
end

-- HOT BAR 2025 (botão de emotes no slot 2)
do
	local cons={}
	local function mine()
		for _,box in ipairs({player:FindFirstChild("Backpack"),player.Character}) do
			for _,o in ipairs(box:GetChildren()) do
				if o:GetAttribute("AngellHotbar") then return o end
			end
		end
	end
	local function make()
		local backpack=player:WaitForChild("Backpack",5)
		if not backpack or not altOn.Hotbar or mine() then return end
		local tool=create("Tool",{Name=string.lower(player.LocaleId)=="fr-fr" and "Émotes" or "Emotes",RequiresHandle=false,CanBeDropped=false})
		tool:SetAttribute("AngellHotbar",true)
		local tools={}
		for _,o in ipairs(backpack:GetChildren()) do if o:IsA("Tool") then table.insert(tools,o) end end
		table.insert(tools,math.min(2,#tools+1),tool)
		for _,o in ipairs(tools) do o.Parent=nil end
		for _,o in ipairs(tools) do o.Parent=backpack end
	end
	altHandlers.Hotbar=function(on)
		disconnect(cons)
		if not on then
			local tool=mine()
			if tool then tool:Destroy() end
			return
		end
		task.spawn(make)
		keep(cons,player.CharacterAdded:Connect(function() task.wait(0.5) make() end))
	end
end

-- BOLA DE NEVE
do
	local cons,tool,busy={},nil,false
	local ICON="rbxthumb://type=Asset&w=150&h=150&id=6123754554"
	local WHITE_SNOW=Color3.fromRGB(244,247,255)
	local function ball(name,parent)
		return create("Part",{Name=name,Shape=Enum.PartType.Ball,Size=Vector3.new(1,1,1),Material=Enum.Material.Sand,Color=WHITE_SNOW,CanCollide=false,Massless=name=="Handle",Parent=parent})
	end
	local function burst(at)
		local impact=create("Part",{Name="SnowballImpact",Size=Vector3.new(0.1,0.1,0.1),Transparency=1,Anchored=true,CanCollide=false,CanQuery=false,CFrame=at,Parent=workspace})
		local e=create("ParticleEmitter",{Texture="rbxassetid://2346141109",Enabled=false,Speed=NumberRange.new(4),Size=NumberSequence.new(0.19,0),SpreadAngle=Vector2.new(180,180),Lifetime=NumberRange.new(1),Parent=impact})
		e:Emit(10)
		Debris:AddItem(impact,1)
	end
	local function throw()
		local char=player.Character
		local humanoid=char and char:FindFirstChildOfClass("Humanoid")
		local root=char and char:FindFirstChild("HumanoidRootPart")
		local handle=tool and tool:FindFirstChild("Handle")
		if busy or not (humanoid and root and handle) or humanoid.Health<=0 then return end
		busy=true
		pcall(function()
			local animation=create("Animation",{AnimationId="rbxassetid://18324269091"})
			local play=(humanoid:FindFirstChildOfClass("Animator") or humanoid):LoadAnimation(animation)
			play.Priority=Enum.AnimationPriority.Action4
			play:Play()
		end)
		task.wait(0.7)
		if root.Parent and handle.Parent then
			handle.Transparency=1
			local target
			if UserInputService.TouchEnabled and not UserInputService.MouseEnabled then
				local camera=workspace.CurrentCamera
				local ray=camera:ViewportPointToRay(camera.ViewportSize.X/2,camera.ViewportSize.Y/2)
				target=ray.Origin+ray.Direction*1000
			else
				target=player:GetMouse().Hit.Position
			end
			local dir=target-(root.Position+Vector3.new(0,1.5,0))
			local flat=Vector3.new(dir.X,0,dir.Z)
			flat=flat.Magnitude>0.1 and flat.Unit or root.CFrame.LookVector
			local forward=UserInputService.MouseBehavior==Enum.MouseBehavior.LockCenter and 120 or math.clamp(dir.Magnitude*2.2,20,120)
			local ballPart=ball("SnowballProjectile",nil)
			ballPart.CFrame=CFrame.new(handle.Position)
			ballPart.Parent=workspace
			ballPart.AssemblyLinearVelocity=flat*forward+Vector3.new(0,25,0)
			local hit
			hit=ballPart.Touched:Connect(function(other)
				if other:IsDescendantOf(char) or other.Name=="SnowballProjectile" then return end
				hit:Disconnect()
				burst(ballPart.CFrame)
				ballPart:Destroy()
			end)
			Debris:AddItem(ballPart,4)
		end
		task.wait(2)
		if handle.Parent then handle.Transparency=0 end
		busy=false
	end
	local function give()
		local backpack=player:WaitForChild("Backpack",5)
		if not backpack or not altOn.Snow then return end
		if tool and (tool.Parent==backpack or tool.Parent==player.Character) then return end
		busy=false
		tool=create("Tool",{Name="SnowballToy",TextureId=ICON,RequiresHandle=true,CanBeDropped=false,GripPos=Vector3.new(0.03,-0.24,-0.01)})
		ball("Handle",tool)
		tool.Activated:Connect(throw)
		tool.Parent=backpack
	end
	altHandlers.Snow=function(on)
		disconnect(cons)
		if tool then tool:Destroy() tool=nil end
		if not on then return end
		task.spawn(give)
		keep(cons,player.CharacterAdded:Connect(function() task.wait(1) give() end))
	end
end

SESSION.StopExtras=function()
	for _,key in ipairs({"Speed12","Tawa","Q2020","Hotbar","Snow"}) do
		if altOn[key] then pcall(setAlt,key,false) end
	end
end

-- SPEED 1.2 (refeito a partir da versão desofuscada: corre mais só no ar; boost de pulo de 8s)
do
	local airSpeed,cons,base,humanoidNow=32,{},nil,nil
	local boosting=false
	local function land()
		if base and humanoidNow and humanoidNow.Parent then humanoidNow.WalkSpeed=base end
		base=nil
	end
	altHandlers.Speed12=function(on)
		disconnect(cons)
		land()
		if not on then return end
		keep(cons,RunService.RenderStepped:Connect(function()
			local char=player.Character
			local humanoid=char and char:FindFirstChildOfClass("Humanoid")
			if humanoid~=humanoidNow then humanoidNow,base=humanoid,nil end
			if not humanoid then return end
			local state=humanoid:GetState()
			local air=state==Enum.HumanoidStateType.Jumping or state==Enum.HumanoidStateType.Freefall
			if air and humanoid.MoveDirection.Magnitude>0 then
				base=base or humanoid.WalkSpeed
				humanoid.WalkSpeed=airSpeed
			else
				land()
			end
		end))
	end

	local boostButton
	local function boost()
		local char=player.Character
		local humanoid=char and char:FindFirstChildOfClass("Humanoid")
		if boosting or not altOn.Speed12 or not humanoid then return end
		boosting=true
		local key=humanoid.UseJumpPower and "JumpPower" or "JumpHeight"
		local old=humanoid[key]
		humanoid[key]=key=="JumpPower" and 100 or 25
		task.spawn(function()
			local finish=os.clock()+8
			while SESSION.Alive and altOn.Speed12 and humanoid.Parent and os.clock()<finish do
				if boostButton then boostButton.Text=string.format("BOOST: %.1fs",finish-os.clock()) end
				task.wait(0.1)
			end
			if humanoid.Parent then humanoid[key]=old end
			if boostButton then boostButton.Text="BOOST (F)" end
			boosting=false
		end)
	end
	track(UserInputService.InputBegan:Connect(function(input,processed)
		if processed then return end
		if input.KeyCode==Enum.KeyCode.G then setAlt("Speed12",not altOn.Speed12) end
		if input.KeyCode==Enum.KeyCode.F then boost() end
	end))

	local list=SESSION.MoveList
	if list then
		local row=create("Frame",{LayoutOrder=101,Size=UDim2.new(1,0,0,30),BackgroundTransparency=1,Parent=list})
		local function button(parent,props)
			props.Font=Enum.Font.FredokaOne props.TextSize=props.TextSize or 18 props.TextColor3=INK
			props.BackgroundColor3=CARD props.BackgroundTransparency=0.25 props.BorderSizePixel=0 props.Parent=parent
			return create("TextButton",props,{corner(),stroke(LINE,1.5)})
		end
		local minus=button(row,{Size=UDim2.fromOffset(34,30),Text="-"})
		local plus=button(row,{Size=UDim2.fromOffset(34,30),Position=UDim2.new(1,-34,0,0),Text="+"})
		local text=label({Size=UDim2.new(1,-76,1,0),Position=UDim2.fromOffset(38,0),Text="velocidade 1.2: 32",TextSize=13,Parent=row})
		local function change(d)
			airSpeed=math.clamp(airSpeed+d,16,80)
			text.Text="velocidade 1.2: "..airSpeed
		end
		minus.MouseButton1Click:Connect(function() change(-2) end)
		plus.MouseButton1Click:Connect(function() change(2) end)
		boostButton=button(list,{LayoutOrder=102,Size=UDim2.new(1,0,0,34),Text="BOOST (F)",TextSize=13})
		boostButton.MouseButton1Click:Connect(boost)
	end
end

-- LOADERS (código baixado de fora)
local function loader(parent,order,text,url)
	local b=create("TextButton",{LayoutOrder=order,Size=UDim2.new(1,0,0,40),Text=text,Font=Enum.Font.FredokaOne,TextSize=13,TextColor3=INK,BackgroundColor3=CARD,BackgroundTransparency=0.25,BorderSizePixel=0,Parent=parent},{corner(),stroke(LINE,1.5)})
	local used=false
	b.MouseButton1Click:Connect(function()
		if used then return end
		used=true
		b.Text="carregando..."
		task.spawn(function()
			local ok,err=pcall(function() loadstring(game:HttpGet(url))() end)
			b.Text=ok and "✓ "..text or "não carregou (veja o F9)"
			if not ok then used=false warn("[Angell] "..text..": "..tostring(err)) end
		end)
	end)
end
local page=create("Frame",{Size=UDim2.new(1,0,0,240),Position=UDim2.fromOffset(0,146),BackgroundTransparency=1,Visible=false,Parent=mainFrame})
local holder=create("Frame",{Size=UDim2.new(1,-30,1,-16),Position=UDim2.fromOffset(15,8),BackgroundTransparency=1,Parent=page},{create("UIListLayout",{Padding=UDim.new(0,8),SortOrder=Enum.SortOrder.LayoutOrder})})
registerTab("Emote","EMOTE",page)
loader(holder,1,"ABRIR EMOTES","https://raw.githubusercontent.com/7yd7/Hub/refs/heads/Branch/GUIS/Emotes.lua")
label({LayoutOrder=2,Size=UDim2.new(1,0,0,60),Text="script de 7yd7 • só avatar R15\nno PC, abre com a tecla ponto (.)",TextSize=12,TextColor3=INK_SOFT,TextWrapped=true,Parent=holder})
end)()

local adjustPage=create("Frame",{Size=UDim2.new(1,0,0,240),Position=UDim2.fromOffset(0,146),BackgroundTransparency=1,Visible=false,Parent=mainFrame})
registerTab("Adjust","ADJUST",adjustPage)

-- leva a aba escolhida pro meio da barra
local function revealTab(key)
	local button=tabButtons[key]
	if not (button and button.Parent) then return end
	local s=mainScale.Scale
	local left=(button.AbsolutePosition.X-tabBar.AbsolutePosition.X)/s+tabBar.CanvasPosition.X
	local target=left-(tabBar.AbsoluteSize.X-button.AbsoluteSize.X)/(2*s)
	tween(tabBar,0.2,{CanvasPosition=Vector2.new(math.max(0,target),0)})
end
showTab=function(key)
	for pageKey,page in pairs(pages) do page.Visible=pageKey==key end
	for buttonKey,button in pairs(tabButtons) do
		tween(button,0.18,{BackgroundTransparency=buttonKey==key and 0 or 0.55})
	end
	task.defer(function() pcall(revealTab,key) end)
end
showTab("Scopes")
boot.Step(0.6)
if not SESSION.Alive then return end

local cards={}
local function updateSelection()
	status.Text=STYLE_INFO[CURRENT_STYLE].Label
	for _,card in ipairs(cards) do
		local selected=card.Name==CURRENT_STYLE
		tween(card.Frame,0.18,{BackgroundTransparency=selected and 0 or 0.4})
		tween(card.Stroke,0.18,{Color=selected and ACCENT or LINE,Thickness=selected and 2.5 or 1.5})
		card.Check.Visible=selected
	end
end
local function selectStyle(styleName)
local selectedStyle=nil
for _,style in ipairs(Styles) do if style.Name==styleName then selectedStyle=style break end end
if not selectedStyle then return end
styleTicket=styleTicket+1
local ticket=styleTicket
local resolvedTexture=resolveTexture(selectedStyle.Texture)
if ticket~=styleTicket or not SESSION.Alive then return end
restoreDisplay()
if equippedGun then restoreGun(equippedGun) end
CURRENT_STYLE=selectedStyle.Name
TEXTURE_ID=resolvedTexture
BEAM_COLOR=selectedStyle.Beam
LUGER_STYLE=selectedStyle.Luger and selectedStyle or nil
updateSelection()
if CURRENT_STYLE=="Normal" then return end
local held=player.Character and player.Character:FindFirstChild(GUN_TOOL_NAME)
if held and held:IsA("Tool") then applyStyleToGun(held) end
local target=findNearestGunDisplay()
if not target then return end
selectedGunDisplay=target
changeDisplayTextures(target)
end

local function makeCard(styleName,parent,order,info,list,onClick)
	info=info or STYLE_INFO[styleName]
	list=list or cards
	local button=create("TextButton",{Name=styleName,LayoutOrder=order,Text="",BackgroundTransparency=1,BorderSizePixel=0,Parent=parent})
	local cardStroke=stroke(LINE,1.5)
	local cardScale=create("UIScale",{})
	local card=create("Frame",{Size=UDim2.fromScale(1,1),AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromScale(0.5,0.5),BackgroundColor3=CARD,BackgroundTransparency=0.4,BorderSizePixel=0,Parent=button},{corner(UDim.new(0,14)),cardStroke,cardScale})
	local dot=create("Frame",{Size=UDim2.fromOffset(22,22),Position=UDim2.new(0,9,0.5,-11),BackgroundColor3=info.Dot,BackgroundTransparency=info.Alpha or 0,BorderSizePixel=0,Parent=card},{corner(UDim.new(1,0)),stroke(INK_SOFT,1,0.55)})
	if info.Fade then gradient(60,info.Dot,info.Fade).Parent=dot end
	if info.Rainbow then
		local keys={}
		for i=0,6 do table.insert(keys,ColorSequenceKeypoint.new(i/6,Color3.fromHSV((i/6)%1,0.7,1))) end
		create("UIGradient",{Rotation=45,Color=ColorSequence.new(keys),Parent=dot})
	end
	local check=label({Size=UDim2.fromScale(1,1),Text="✓",TextSize=14,TextColor3=WHITE,TextStrokeColor3=Color3.fromRGB(52,62,112),TextStrokeTransparency=0.2,Visible=false,Parent=dot})
	local nameLabel=label({Size=UDim2.new(1,-42,1,0),Position=UDim2.fromOffset(37,0),Text=info.Label,TextScaled=true,TextXAlignment=Enum.TextXAlignment.Left,Parent=card})
	create("UITextSizeConstraint",{MaxTextSize=13,Parent=nameLabel})
	table.insert(list,{Name=styleName,Frame=card,Stroke=cardStroke,Check=check})
	button.MouseEnter:Connect(function() tween(cardScale,0.12,{Scale=1.03}) end)
	button.MouseLeave:Connect(function() tween(cardScale,0.12,{Scale=1}) end)
	button.MouseButton1Click:Connect(function()
		cardScale.Scale=0.92
		tween(cardScale,0.25,{Scale=1},Enum.EasingStyle.Back)
		if onClick then onClick() else selectStyle(styleName) end
	end)
end
for index,style in ipairs(Styles) do makeCard(style.Name,style.Luger and lugerGrid or scopeGrid,index) end
makeCard("Normal",lugerGrid,0)
updateSelection()

local bombCards={}
local function updateBombSelection()
	for _,card in ipairs(bombCards) do
		local selected=card.Name==CURRENT_BOMB
		tween(card.Frame,0.18,{BackgroundTransparency=selected and 0 or 0.4})
		tween(card.Stroke,0.18,{Color=selected and ACCENT or LINE,Thickness=selected and 2.5 or 1.5})
		card.Check.Visible=selected
	end
end
local function selectBomb(name)
	CURRENT_BOMB=name
	if name=="Normal" then restoreBombs() else scanBombs() paintAllBombs() end
	updateBombSelection()
end
for index,item in ipairs(BOMB_COLORS) do
	local info={Label=item.Name,Dot=item.Dot or item.Color or WHITE,Rainbow=item.Rainbow}
	makeCard(item.Name,bombGrid,index,info,bombCards,function() selectBomb(item.Name) end)
end
onBombChanged=updateBombSelection
updateBombSelection()

label({Size=UDim2.new(1,0,0,18),Position=UDim2.new(0,0,1,-26),Text="✦ made by Angell ✦",TextSize=11,TextColor3=INK_SOFT,Parent=mainFrame})

-- botão flutuante: redondinho, pastel, com estrela; dá pra arrastar
-- arraste pra onde quiser (a posição fica salva)
local topCfg={Size=SESSION.Mobile and 46 or 56,X=14,Y=130,Op=100,Float=true,Theme="Pastel"} -- Op = opacidade em %; tudo isso (e o tema) dá pra mudar na aba ADJUST
pcall(function()
	if isfile and readfile and isfile("Angell_ajustes.json") then
		local data=game:GetService("HttpService"):JSONDecode(readfile("Angell_ajustes.json"))
		for _,key in ipairs(data.Float and {"Size","X","Y","Op"} or {}) do
			if type(data[key])=="number" then topCfg[key]=data[key] end
		end
		if type(data.Theme)=="string" then topCfg.Theme=data.Theme end
	end
end)
local topBtn=create("TextButton",{Name="AngellFloatButton",Size=UDim2.fromOffset(topCfg.Size,topCfg.Size),Position=UDim2.fromOffset(topCfg.X,topCfg.Y),Text="",AutoButtonColor=false,BackgroundColor3=WHITE,BackgroundTransparency=1-topCfg.Op/100,BorderSizePixel=0,ZIndex=10,Parent=screenGui},{corner(UDim.new(1,0)),stroke(LINE,3),gradient(120,SKY,LAVENDER,BLUSH)})
local topIcon=label({Size=UDim2.fromScale(1,1),Text="★",TextSize=30,TextColor3=ACCENT,Parent=topBtn})

local function enableDrag(dragTarget,moveTarget,onClick)
	local dragging,moved=false,false
	local activeInput,dragStart,startPos
	dragTarget.InputBegan:Connect(function(input)
		if input.UserInputType~=Enum.UserInputType.MouseButton1 and input.UserInputType~=Enum.UserInputType.Touch then return end
		dragging,moved=true,false
		activeInput,dragStart,startPos=input,input.Position,moveTarget.Position
		local connection
		connection=input.Changed:Connect(function()
			if input.UserInputState~=Enum.UserInputState.End then return end
			connection:Disconnect()
			dragging=false
			if onClick and not moved then onClick() end
		end)
	end)
	track(UserInputService.InputChanged:Connect(function(input)
		if not dragging then return end
		local mouseMove=activeInput.UserInputType==Enum.UserInputType.MouseButton1 and input.UserInputType==Enum.UserInputType.MouseMovement
		if not mouseMove and input~=activeInput then return end
		local delta=input.Position-dragStart
		if delta.Magnitude>6 then moved=true end
		if moved then moveTarget.Position=UDim2.new(startPos.X.Scale,startPos.X.Offset+delta.X,startPos.Y.Scale,startPos.Y.Offset+delta.Y) end
	end))
end

local panelOpen=true
local function setPanelOpen(open)
	if open==panelOpen then return end
	panelOpen=open
	tween(topIcon,0.15,{TextColor3=open and ACCENT or HOVER})
	if open then
		mainScale.Scale=fitScale*0.85
		mainFrame.Visible=true
		tween(mainScale,0.3,{Scale=fitScale},Enum.EasingStyle.Back)
	else
		mainFrame.Visible=false
	end
end
topIcon.TextColor3=ACCENT
minimizeBtn.MouseButton1Click:Connect(function() setPanelOpen(false) end)
-- a estrela balança de leve
topIcon.ZIndex=11
topIcon.Rotation=-8
TweenService:Create(topIcon,TweenInfo.new(1.4,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut,-1,true),{Rotation=8}):Play()

-- aba ADJUST: tema, tamanho, posição e opacidade do botão flutuante
-- (dentro de uma função própria pra não estourar o limite de 200 variáveis locais do arquivo principal)
do
local function buildAdjustTab()
	local HttpService=game:GetService("HttpService")
	local DEFAULT={Size=SESSION.Mobile and 46 or 56,X=14,Y=130,Op=100}
	local valueLabels={}
	local saveTicket=0
	local function applyTopBtn()
		local cam=workspace.CurrentCamera
		local vp=cam and cam.ViewportSize or Vector2.new(1280,720)
		topCfg.Size=math.clamp(math.floor(topCfg.Size+0.5),24,80)
		topCfg.X=math.clamp(math.floor(topCfg.X+0.5),0,math.max(0,vp.X-topCfg.Size))
		topCfg.Y=math.clamp(math.floor(topCfg.Y+0.5),0,math.max(0,vp.Y-topCfg.Size))
		topCfg.Op=math.clamp(math.floor(topCfg.Op/5+0.5)*5,20,100)
		topBtn.Size=UDim2.fromOffset(topCfg.Size,topCfg.Size)
		topBtn.Position=UDim2.fromOffset(topCfg.X,topCfg.Y)
		topBtn.BackgroundTransparency=1-topCfg.Op/100
		topIcon.TextSize=math.floor(topCfg.Size*0.55)
		for key,valueLabel in pairs(valueLabels) do
			valueLabel.Text=key=="Op" and (topCfg.Op.."%") or tostring(topCfg[key])
		end
	end
	local function scheduleSave()
		saveTicket=saveTicket+1
		local mine=saveTicket
		task.delay(0.6,function()
			if mine~=saveTicket then return end
			pcall(function() writefile("Angell_ajustes.json",HttpService:JSONEncode(topCfg)) end)
		end)
	end
	miraApi.Persist=scheduleSave
	enableDrag(topBtn,topBtn,function() setPanelOpen(not panelOpen) end)
	track(UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType~=Enum.UserInputType.MouseButton1 and input.UserInputType~=Enum.UserInputType.Touch then return end
		local p=topBtn.Position
		if p.X.Offset==topCfg.X and p.Y.Offset==topCfg.Y then return end
		topCfg.X,topCfg.Y=p.X.Offset,p.Y.Offset
		task.defer(function() applyTopBtn() scheduleSave() end)
	end))
	topBtn.MouseEnter:Connect(function() tween(topBtn,0.12,{BackgroundTransparency=math.max(0,1-topCfg.Op/100-0.12)}) end)
	topBtn.MouseLeave:Connect(function() tween(topBtn,0.12,{BackgroundTransparency=1-topCfg.Op/100}) end)

	-- ===== temas =====
	local function rgb(r,g,b) return Color3.fromRGB(r,g,b) end
	local THEMES={
		{Name="Pastel",Ink=rgb(52,62,112),InkSoft=rgb(116,126,174),Sky=rgb(184,220,255),Lav=rgb(232,220,255),Blush=rgb(255,228,242),Accent=rgb(139,128,255),Halo=rgb(255,205,90),Card=rgb(254,254,254),Line=rgb(255,255,255),Hover=rgb(255,170,195)},
		{Name="Sakura",Ink=rgb(110,40,80),InkSoft=rgb(168,100,136),Sky=rgb(255,200,222),Lav=rgb(255,224,238),Blush=rgb(255,240,246),Accent=rgb(240,98,160),Halo=rgb(255,214,120),Card=rgb(254,254,254),Line=rgb(255,255,255),Hover=rgb(255,176,208)},
		{Name="Menta",Ink=rgb(30,84,70),InkSoft=rgb(92,140,124),Sky=rgb(188,240,220),Lav=rgb(222,248,236),Blush=rgb(244,252,226),Accent=rgb(40,184,140),Halo=rgb(255,214,110),Card=rgb(254,254,254),Line=rgb(255,255,255),Hover=rgb(170,236,206)},
		{Name="Oceano",Ink=rgb(24,60,100),InkSoft=rgb(84,120,160),Sky=rgb(150,205,245),Lav=rgb(190,226,250),Blush=rgb(222,242,255),Accent=rgb(30,136,229),Halo=rgb(255,214,110),Card=rgb(254,254,254),Line=rgb(255,255,255),Hover=rgb(160,212,250)},
		{Name="Pôr do sol",Ink=rgb(100,44,60),InkSoft=rgb(160,100,110),Sky=rgb(255,196,150),Lav=rgb(255,170,185),Blush=rgb(214,170,240),Accent=rgb(240,100,70),Halo=rgb(255,230,120),Card=rgb(254,254,254),Line=rgb(255,255,255),Hover=rgb(255,190,150)},
		{Name="Noite",Ink=rgb(232,234,255),InkSoft=rgb(150,156,205),Sky=rgb(30,32,66),Lav=rgb(44,36,84),Blush=rgb(60,36,96),Accent=rgb(160,140,255),Halo=rgb(255,205,90),Card=rgb(46,48,84),Line=rgb(84,86,140),Hover=rgb(96,92,170)},
		{Name="Noir",Ink=rgb(236,236,240),InkSoft=rgb(150,150,162),Sky=rgb(18,18,22),Lav=rgb(30,28,34),Blush=rgb(44,28,34),Accent=rgb(255,70,90),Halo=rgb(255,205,90),Card=rgb(40,40,46),Line=rgb(78,78,88),Hover=rgb(120,50,62)},
		{Name="Neon",Ink=rgb(226,255,250),InkSoft=rgb(120,190,190),Sky=rgb(10,24,44),Lav=rgb(24,16,52),Blush=rgb(48,12,60),Accent=rgb(0,229,200),Halo=rgb(255,64,200),Card=rgb(22,32,58),Line=rgb(0,150,150),Hover=rgb(0,110,120)},
		{Name="Cereja",Ink=rgb(100,24,40),InkSoft=rgb(170,90,105),Sky=rgb(255,205,205),Lav=rgb(255,225,225),Blush=rgb(255,240,240),Accent=rgb(220,40,70),Halo=rgb(255,214,120),Card=rgb(254,254,254),Line=rgb(255,255,255),Hover=rgb(255,170,180)},
		{Name="Limão",Ink=rgb(60,80,10),InkSoft=rgb(120,140,60),Sky=rgb(240,250,170),Lav=rgb(225,245,190),Blush=rgb(250,255,215),Accent=rgb(120,170,20),Halo=rgb(255,190,60),Card=rgb(254,254,254),Line=rgb(255,255,255),Hover=rgb(215,240,130)},
		{Name="Lavanda",Ink=rgb(60,40,110),InkSoft=rgb(130,110,180),Sky=rgb(215,205,255),Lav=rgb(235,225,255),Blush=rgb(248,240,255),Accent=rgb(130,90,220),Halo=rgb(255,214,120),Card=rgb(254,254,254),Line=rgb(255,255,255),Hover=rgb(205,180,250)},
		{Name="Café",Ink=rgb(80,45,25),InkSoft=rgb(140,105,80),Sky=rgb(240,215,185),Lav=rgb(232,205,175),Blush=rgb(250,235,215),Accent=rgb(150,90,50),Halo=rgb(255,205,100),Card=rgb(254,254,254),Line=rgb(255,255,255),Hover=rgb(225,185,140)},
		{Name="Gelo",Ink=rgb(30,70,100),InkSoft=rgb(100,140,165),Sky=rgb(225,245,255),Lav=rgb(235,250,255),Blush=rgb(245,252,255),Accent=rgb(60,170,220),Halo=rgb(255,225,130),Card=rgb(254,254,254),Line=rgb(255,255,255),Hover=rgb(190,230,250)},
		{Name="Floresta",Ink=rgb(225,245,230),InkSoft=rgb(140,185,155),Sky=rgb(16,40,30),Lav=rgb(22,52,38),Blush=rgb(34,60,40),Accent=rgb(80,220,130),Halo=rgb(255,214,110),Card=rgb(30,58,44),Line=rgb(60,110,80),Hover=rgb(50,110,75)},
		{Name="Ameixa",Ink=rgb(245,230,250),InkSoft=rgb(180,150,195),Sky=rgb(36,16,48),Lav=rgb(52,24,66),Blush=rgb(70,28,72),Accent=rgb(210,110,240),Halo=rgb(255,205,90),Card=rgb(58,32,74),Line=rgb(110,70,135),Hover=rgb(110,60,130)},
		{Name="Ouro",Ink=rgb(255,240,200),InkSoft=rgb(190,165,110),Sky=rgb(20,18,12),Lav=rgb(34,28,14),Blush=rgb(50,40,16),Accent=rgb(255,196,40),Halo=rgb(255,230,140),Card=rgb(44,38,22),Line=rgb(120,100,40),Hover=rgb(110,88,24)},
		{Name="Vampiro",Ink=rgb(255,225,228),InkSoft=rgb(190,140,148),Sky=rgb(30,10,14),Lav=rgb(48,14,22),Blush=rgb(66,16,28),Accent=rgb(255,60,90),Halo=rgb(255,170,120),Card=rgb(52,22,30),Line=rgb(120,50,62),Hover=rgb(125,34,52)},
		{Name="Galáxia",Ink=rgb(230,235,255),InkSoft=rgb(140,150,205),Sky=rgb(10,12,40),Lav=rgb(26,14,60),Blush=rgb(44,16,80),Accent=rgb(120,150,255),Halo=rgb(255,120,220),Card=rgb(24,26,66),Line=rgb(70,76,150),Hover=rgb(60,70,150)},
	}
	local themeByName={}
	for _,theme in ipairs(THEMES) do themeByName[theme.Name]=theme end
	local function sameColor(a,b)
		return math.abs(a.R-b.R)<0.0015 and math.abs(a.G-b.G)<0.0015 and math.abs(a.B-b.B)<0.0015
	end
	-- troca as cores de tudo que já foi desenhado: compara com as cores do tema atual e põe as do novo
	local function applyTheme(name)
		local theme=themeByName[name]
		if not theme then return end
		local old={Ink=INK,InkSoft=INK_SOFT,Sky=SKY,Lav=LAVENDER,Blush=BLUSH,Accent=ACCENT,Halo=HALO,Card=CARD,Line=LINE}
		INK,INK_SOFT,SKY,LAVENDER,BLUSH=theme.Ink,theme.InkSoft,theme.Sky,theme.Lav,theme.Blush
		ACCENT,HALO,CARD,LINE,HOVER=theme.Accent,theme.Halo,theme.Card,theme.Line,theme.Hover
		local function remap(object,property,roles)
			local value=object[property]
			for _,role in ipairs(roles) do
				if sameColor(value,old[role]) then object[property]=theme[role] return end
			end
		end
		for _,object in ipairs(screenGui:GetDescendants()) do
			if object:IsA("UIStroke") then
				remap(object,"Color",{"Line","Accent","Halo"})
			elseif object:IsA("UIGradient") then
				local keys=object.Color.Keypoints
				if #keys==3 and sameColor(keys[1].Value,old.Sky) and sameColor(keys[2].Value,old.Lav) and sameColor(keys[3].Value,old.Blush) then
					object.Color=ColorSequence.new({ColorSequenceKeypoint.new(0,theme.Sky),ColorSequenceKeypoint.new(0.5,theme.Lav),ColorSequenceKeypoint.new(1,theme.Blush)})
				end
			elseif object:IsA("GuiObject") then
				remap(object,"BackgroundColor3",{"Card"})
				if object:IsA("TextLabel") or object:IsA("TextButton") or object:IsA("TextBox") then
					remap(object,"TextColor3",{"Ink","InkSoft","Accent"})
					remap(object,"TextStrokeColor3",{"Ink"})
					if object:IsA("TextBox") then remap(object,"PlaceholderColor3",{"InkSoft"}) end
				end
				if object:IsA("ScrollingFrame") then remap(object,"ScrollBarImageColor3",{"Accent"}) end
			end
		end
	end

	local list=create("ScrollingFrame",{
		Size=UDim2.new(1,-24,0,232),Position=UDim2.fromOffset(12,4),BackgroundTransparency=1,BorderSizePixel=0,
		ScrollBarThickness=3,ScrollBarImageColor3=ACCENT,ScrollingDirection=Enum.ScrollingDirection.Y,CanvasSize=UDim2.new(),AutomaticCanvasSize=Enum.AutomaticSize.Y,Parent=adjustPage,
	},{
		create("UIListLayout",{Padding=UDim.new(0,6),SortOrder=Enum.SortOrder.LayoutOrder}),
		create("UIPadding",{PaddingTop=UDim.new(0,3),PaddingBottom=UDim.new(0,3),PaddingLeft=UDim.new(0,3),PaddingRight=UDim.new(0,3)}),
	})

	-- seletor de tema (topo da aba)
	label({Size=UDim2.new(1,-6,0,16),LayoutOrder=0,Text="TEMA",Font=Enum.Font.GothamBold,TextSize=10,TextColor3=INK_SOFT,TextXAlignment=Enum.TextXAlignment.Left,Parent=list})
	local themeGrid=create("Frame",{LayoutOrder=1,Size=UDim2.new(1,0,0,0),AutomaticSize=Enum.AutomaticSize.Y,BackgroundTransparency=1,Parent=list},{
		create("UIGridLayout",{CellSize=UDim2.fromOffset(121,34),CellPadding=UDim2.fromOffset(8,6),SortOrder=Enum.SortOrder.LayoutOrder}),
	})
	local chipStrokes={}
	local function refreshChips()
		for name,chipStroke in pairs(chipStrokes) do
			local selected=name==topCfg.Theme
			chipStroke.Color=selected and ACCENT or LINE
			chipStroke.Thickness=selected and 2.5 or 1.5
		end
	end
	for index,theme in ipairs(THEMES) do
		local chipStroke=stroke(LINE,1.5)
		chipStrokes[theme.Name]=chipStroke
		local chip=create("TextButton",{LayoutOrder=index,Text="",BackgroundColor3=CARD,BackgroundTransparency=0.4,AutoButtonColor=false,BorderSizePixel=0,Parent=themeGrid},{corner(UDim.new(1,0)),chipStroke})
		for dotIndex,color in ipairs({theme.Sky,theme.Blush,theme.Accent}) do
			create("Frame",{Size=UDim2.fromOffset(12,12),Position=UDim2.new(0,12+(dotIndex-1)*9,0.5,-6),BackgroundColor3=color,BorderSizePixel=0,ZIndex=dotIndex+1,Parent=chip},{corner(UDim.new(1,0)),stroke(Color3.fromRGB(140,140,150),1,0.6)})
		end
		local chipName=label({Size=UDim2.new(1,-56,1,0),Position=UDim2.fromOffset(50,0),Text=theme.Name,TextScaled=true,TextXAlignment=Enum.TextXAlignment.Left,Parent=chip})
		create("UITextSizeConstraint",{MaxTextSize=12,Parent=chipName})
		chip.MouseButton1Click:Connect(function()
			topCfg.Theme=theme.Name
			applyTheme(theme.Name)
			refreshChips()
			scheduleSave()
		end)
	end

	label({Size=UDim2.new(1,-6,0,16),LayoutOrder=2,Text="BOTÃO ★ FLUTUANTE",Font=Enum.Font.GothamBold,TextSize=10,TextColor3=INK_SOFT,TextXAlignment=Enum.TextXAlignment.Left,Parent=list})

	local function holdButton(button,onStep)
		local ticket=0
		local function stop()
			ticket=ticket+1
			tween(button,0.1,{BackgroundColor3=CARD,BackgroundTransparency=0.2})
		end
		button.MouseButton1Down:Connect(function()
			ticket=ticket+1
			local mine=ticket
			tween(button,0.08,{BackgroundColor3=HOVER,BackgroundTransparency=0})
			onStep(1)
			task.spawn(function()
				task.wait(0.4)
				local count=0
				while mine==ticket and screenGui.Parent do
					count=count+1
					onStep(math.min(1+math.floor(count/12),6))
					task.wait(0.05)
				end
			end)
		end)
		button.MouseButton1Up:Connect(stop)
		button.MouseLeave:Connect(stop)
	end
	local function stepButton(parent,text,x)
		return create("TextButton",{Size=UDim2.fromOffset(28,28),Position=UDim2.new(0,x,0.5,-14),Text=text,Font=Enum.Font.FredokaOne,TextSize=18,TextColor3=INK,BackgroundColor3=CARD,BackgroundTransparency=0.2,AutoButtonColor=false,BorderSizePixel=0,Parent=parent},{corner(UDim.new(1,0))})
	end
	local function addRow(order,key,title,step)
		local card=create("Frame",{LayoutOrder=order,Size=UDim2.new(1,0,0,40),BackgroundColor3=CARD,BackgroundTransparency=0.4,BorderSizePixel=0,Parent=list},{corner(UDim.new(0,14)),stroke(LINE,1.5)})
		label({Size=UDim2.new(0,100,1,0),Position=UDim2.fromOffset(14,0),Text=title,TextSize=13,TextXAlignment=Enum.TextXAlignment.Left,Parent=card})
		local minusButton=stepButton(card,"-",122)
		valueLabels[key]=label({Size=UDim2.fromOffset(50,40),Position=UDim2.fromOffset(154,0),Text="",TextSize=14,Parent=card})
		local plusButton=stepButton(card,"+",208)
		local function move(direction,mult)
			topCfg[key]=topCfg[key]+direction*step*(key=="Op" and 1 or mult)
			applyTopBtn()
			scheduleSave()
		end
		holdButton(minusButton,function(mult) move(-1,mult) end)
		holdButton(plusButton,function(mult) move(1,mult) end)
	end
	addRow(3,"Size","Tamanho",1)
	addRow(4,"X","Posição X",1)
	addRow(5,"Y","Posição Y",1)
	addRow(6,"Op","Opacidade",5)

	local resetButton=create("TextButton",{LayoutOrder=50,Size=UDim2.new(1,0,0,34),Text="RESETAR",Font=Enum.Font.FredokaOne,TextSize=13,TextColor3=INK,BackgroundColor3=CARD,BackgroundTransparency=0.25,AutoButtonColor=false,BorderSizePixel=0,Parent=list},{corner(UDim.new(1,0)),stroke(LINE,1.5)})
	resetButton.MouseButton1Click:Connect(function()
		for key,value in pairs(DEFAULT) do topCfg[key]=value end
		applyTopBtn()
		scheduleSave()
	end)
	-- >>> CONFIGS
	-- exportar / importar as configs (tema, botão ★, funções ligadas)
	-- de propósito SEM os recolors (scopes, luger e fake bomb ficam de fora)
	do
		local CONFIG_FILE="Angell_config.json"
		local function listOn(map)
			local names={}
			for name,on in pairs(map) do if on==true then table.insert(names,name) end end
			table.sort(names)
			return names
		end
		local function buildConfigText()
			return HttpService:JSONEncode({
				app="Angell",
				versao=1,
				tema=topCfg.Theme,
				botao={Size=topCfg.Size,X=topCfg.X,Y=topCfg.Y,Op=topCfg.Op},
				hub=N4T and listOn(N4T.states) or {},
				alt=listOn(altOn),
			})
		end
		local function copyText(text)
			local copier=setclipboard or toclipboard
			if not copier then return false end
			return (pcall(copier,text))
		end
		local function saveText(text)
			if not writefile then return false end
			return (pcall(writefile,CONFIG_FILE,text))
		end
		local function readConfigFile()
			if not (isfile and readfile) then return nil end
			local ok,text=pcall(function() if isfile(CONFIG_FILE) then return readfile(CONFIG_FILE) end end)
			if ok and type(text)=="string" and text~="" then return text end
			return nil
		end
		local function applyConfigText(text)
			local ok,config=pcall(function() return HttpService:JSONDecode(text) end)
			if not ok or type(config)~="table" or config.app~="Angell" then return false end
			if type(config.tema)=="string" and themeByName[config.tema] then
				topCfg.Theme=config.tema
				applyTheme(config.tema)
				refreshChips()
			end
			if type(config.botao)=="table" then
				for _,key in ipairs({"Size","X","Y","Op"}) do
					if type(config.botao[key])=="number" then topCfg[key]=config.botao[key] end
				end
				applyTopBtn()
			end
			scheduleSave()
			if N4T and type(config.hub)=="table" then
				local want={}
				for _,name in ipairs(config.hub) do want[name]=true end
				local names={}
				for name in pairs(N4T.states) do table.insert(names,name) end
				table.sort(names)
				for _,name in ipairs(names) do
					if (N4T.states[name]==true)~=(want[name]==true) then N4T.toggle(name) end
				end
			end
			if type(config.alt)=="table" then
				local want={}
				for _,key in ipairs(config.alt) do want[key]=true end
				local keys={}
				for key in pairs(altOn) do table.insert(keys,key) end
				table.sort(keys)
				for _,key in ipairs(keys) do
					if altOn[key]~=(want[key]==true) then setAlt(key,want[key]==true) end
				end
			end
			return true
		end

		label({Size=UDim2.new(1,-6,0,16),LayoutOrder=51,Text="CONFIGS (SEM OS RECOLORS)",Font=Enum.Font.GothamBold,TextSize=10,TextColor3=INK_SOFT,TextXAlignment=Enum.TextXAlignment.Left,Parent=list})
		local configRow=create("Frame",{LayoutOrder=52,Size=UDim2.new(1,0,0,34),BackgroundTransparency=1,Parent=list})
		local function configButton(text,position)
			return create("TextButton",{Size=UDim2.new(0.5,-3,1,0),Position=position,Text=text,Font=Enum.Font.FredokaOne,TextScaled=true,TextColor3=INK,BackgroundColor3=CARD,BackgroundTransparency=0.25,AutoButtonColor=false,BorderSizePixel=0,Parent=configRow},{corner(UDim.new(1,0)),stroke(LINE,1.5),create("UITextSizeConstraint",{MaxTextSize=13}),create("UIPadding",{PaddingLeft=UDim.new(0,8),PaddingRight=UDim.new(0,8)})})
		end
		local exportButton=configButton("EXPORTAR",UDim2.new(0,0,0,0))
		local importButton=configButton("IMPORTAR",UDim2.new(0.5,3,0,0))
		local flashTickets={}
		local function flash(button,original,message)
			flashTickets[button]=(flashTickets[button] or 0)+1
			local mine=flashTickets[button]
			button.Text=message
			task.delay(2.5,function()
				if flashTickets[button]==mine and button.Parent then button.Text=original end
			end)
		end
		exportButton.MouseButton1Click:Connect(function()
			local text=buildConfigText()
			local copied=copyText(text)
			local saved=saveText(text)
			if copied and saved then flash(exportButton,"EXPORTAR","✓ COPIADO + SALVO")
			elseif copied then flash(exportButton,"EXPORTAR","✓ COPIADO")
			elseif saved then flash(exportButton,"EXPORTAR","✓ SALVO")
			else
				print("[Angell] configs (copie e guarde): "..text)
				flash(exportButton,"EXPORTAR","VEJA O CONSOLE")
			end
		end)
		importButton.MouseButton1Click:Connect(function()
			local text=readConfigFile()
			if not text then flash(importButton,"IMPORTAR","SEM ARQUIVO") return end
			flash(importButton,"IMPORTAR",applyConfigText(text) and "✓ IMPORTADO" or "ARQUIVO INVÁLIDO")
		end)
	end
	-- <<< CONFIGS
	label({Size=UDim2.new(1,-6,0,100),LayoutOrder=100,Text="Segure - ou + pra mudar mais rápido. Posição X vai pra direita, Y vai pra baixo. Se o executor permitir, o tema e os valores ficam salvos. EXPORTAR copia e salva em Angell_config.json o tema, o botão ★, as funções ligadas e o cursor da mira (os recolors ficam de fora); IMPORTAR carrega esse arquivo de volta.",Font=Enum.Font.GothamMedium,TextSize=11,TextColor3=INK_SOFT,TextWrapped=true,Parent=list})
	applyTopBtn()
	if not themeByName[topCfg.Theme] then topCfg.Theme="Pastel" end
	applyTheme(topCfg.Theme)
	refreshChips()
end
buildAdjustTab()
end
boot.Step(0.75)
if not SESSION.Alive then return end
enableDrag(titleBar,mainFrame)

local function setupTool(tool)
if not tool:IsA("Tool") then return end
if isBombTool(tool) then setupBomb(tool) return end
if tool.Name~=GUN_TOOL_NAME then return end
if connectedTools[tool] then return end
connectedTools[tool]=true
toolEffectConnections[tool]={}
local function prepareEffect(o)
if not (o:IsA("Beam") or o:IsA("Trail")) then return end
saveGunOriginal(o,"Color")
saveGunOriginal(o,"Transparency")
local connection=o:GetPropertyChangedSignal("Color"):Connect(function()
if equippedGun~=tool then return end
if CURRENT_STYLE=="Normal" then return end
if not o.Parent then return end
if CURRENT_STYLE=="GhostScope" then changeGunObject(o) else applyEffectColor(o) end
end)
table.insert(toolEffectConnections[tool],connection)
if equippedGun==tool and CURRENT_STYLE~="Normal" then changeGunObject(o) end
end
for _,o in ipairs(tool:GetDescendants()) do prepareEffect(o) end
gunDescendantConnections[tool]=tool.DescendantAdded:Connect(function(o)
if o:IsA("Beam") or o:IsA("Trail") then prepareEffect(o) end
if equippedGun==tool and CURRENT_STYLE~="Normal" then changeGunObject(o) end
end)
track(tool.Equipped:Connect(function()
equippedGun=tool
if CURRENT_STYLE~="Normal" then applyStyleToGun(tool) end
end))
track(tool.Unequipped:Connect(function() restoreGun(tool) end))
track(tool.Destroying:Connect(function()
connectedTools[tool]=nil
if toolEffectConnections[tool] then for _,c in ipairs(toolEffectConnections[tool]) do c:Disconnect() end toolEffectConnections[tool]=nil end
if gunDescendantConnections[tool] then gunDescendantConnections[tool]:Disconnect() gunDescendantConnections[tool]=nil end
end))
if tool.Parent==player.Character then
equippedGun=tool
if CURRENT_STYLE~="Normal" then applyStyleToGun(tool) end
end
end
local function setupCharacter(character)
for _,o in ipairs(character:GetChildren()) do if o:IsA("Tool") then setupTool(o) end end
track(character.ChildAdded:Connect(function(o) if o:IsA("Tool") then setupTool(o) end end))
end
local function setupBackpack()
local backpack=player:WaitForChild("Backpack")
if not SESSION.Alive then return end
for _,o in ipairs(backpack:GetChildren()) do if o:IsA("Tool") then setupTool(o) end end
track(backpack.ChildAdded:Connect(function(o) if o:IsA("Tool") then setupTool(o) end end))
end
boot.Step(0.82)
if not SESSION.Alive then return end
SESSION.Cleanup=function()
if SESSION.RestoreCursor then SESSION.RestoreCursor() end
if SESSION.StopExtras then SESSION.StopExtras() end
if N4T then pcall(N4T.shutdown) end
CURRENT_STYLE="Normal"
CURRENT_BOMB="Normal"
onBombChanged=nil
restoreBombs()
onAltChanged=nil
for key in pairs(altOn) do altOn[key]=false end
pcall(altHandlers.Mochila,false)
pcall(altHandlers.Slot1,false)
pcall(altHandlers.ESP,false)
LUGER_STYLE=nil
for _,list in pairs(toolEffectConnections) do for _,c in ipairs(list) do c:Disconnect() end end
for _,c in pairs(gunDescendantConnections) do c:Disconnect() end
restoreDisplay()
for o,props in pairs(originalGunProperties) do if o and o.Parent then for p,v in pairs(props) do pcall(function() o[p]=v end) end end end
originalGunProperties={}
equippedGun=nil
screenGui:Destroy()
end
if player.Character then setupCharacter(player.Character) end
track(player.CharacterAdded:Connect(function(character)
equippedGun=nil
originalGunProperties={}
setupCharacter(character)
end))
setupBackpack()
if not SESSION.Alive then return end
track(workspace.DescendantAdded:Connect(function(o)
if isPlacedBomb(o) then task.defer(function() if SESSION.Alive and o.Parent then setupBomb(o) end end) end
if o.Name~=TARGET_NAME then return end
task.spawn(function()
task.wait(0.15)
if not SESSION.Alive or CURRENT_STYLE=="Normal" then return end
local nearest=findNearestGunDisplay()
if not nearest then return end
selectedGunDisplay=nearest
changeDisplayTextures(nearest)
end)
end))
local lastChroma=0
track(RunService.Heartbeat:Connect(function()
if not (LUGER_STYLE and LUGER_STYLE.Chroma) or os.clock()-lastChroma<0.05 then return end
lastChroma=os.clock()
local c=lugerColor()
for _,store in ipairs({originalGunProperties,originalDisplayTextures}) do
for o in pairs(store) do if o.Parent then pcall(lugerSet,o,c) end end
end
end))
-- texturas dos scopes/luger: converte tudo agora, enquanto a tela de loading está aberta (a barra anda junto)
local preload={Done=false}
task.spawn(function()
local ids={}
for _,style in ipairs(Styles) do if style.Texture then table.insert(ids,style.Texture) end end
local total=#ids
local nextIndex,finished,workersLeft=1,0,math.min(5,total)
if total==0 then preload.Done=true return end
-- vários workers ao mesmo tempo: cada textura demora pra baixar/converter, então em fila ficava lento
for _=1,workersLeft do
task.spawn(function()
while SESSION.Alive do
local index=nextIndex
if index>total then break end
nextIndex=index+1
pcall(resolveTexture,ids[index])
finished=finished+1
boot.Set(0.86+0.13*finished/total)
end
workersLeft=workersLeft-1
if workersLeft==0 then preload.Done=true end
end)
end
end)
local lastRainbow=0
track(RunService.Heartbeat:Connect(function()
if CURRENT_BOMB~="Rainbow" or os.clock()-lastRainbow<0.05 then return end
lastRainbow=os.clock()
paintAllBombs()
end))
track(UserInputService.InputBegan:Connect(function(input,processed)
if processed or not N4T then return end
if input.KeyCode==Enum.KeyCode.Y then N4T.toggle("CONFETE") end
end))
scanBombs(true)
do
local waitedSince=os.clock()
while not preload.Done and SESSION.Alive and os.clock()-waitedSince<40 do RunService.Heartbeat:Wait() end
end
boot.Finish()
print("[Angell] Painel carregado")
angellLog("entrou")
