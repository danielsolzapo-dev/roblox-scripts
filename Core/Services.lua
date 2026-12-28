

local SK_HUB_VERSION = "v1.0.127"

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")

local hex = Color3.fromHex
local T = {
    Window = hex("07090D"), Panel = hex("0D1117"), Panel2 = hex("141B24"),
    Input = hex("0A0E14"), Line = hex("1E2936"), Edge = hex("2B3A4A"),
    Text = hex("F2F7FA"), Muted = hex("94A3B8"), Ink = hex("071018"),
    Off = hex("2A3542"), Good = hex("34D399"), Warn = hex("FFC466"),
    Error = hex("FF707B"), Teal = hex("14B8A6"), Violet = hex("7C6CF0"),
    White = Color3.new(1,1,1), Black = Color3.new(0,0,0),
    Colors = {Roxo=hex("A78BFA"), Azul=hex("60A5FA"), Vermelho=hex("FF707B")},
    Font = Enum.Font.Gotham, Bold = Enum.Font.GothamBold,
    Width=760, Height=520, Header=56, Footer=48, Sidebar=172, Radius=18,
    Hover=.16, Slide=.18, Switch=.2, Open=.24, Toast=.22,
}
local names = {"Roxo","Azul","Vermelho"}
local V, U, P = Vector2.new, UDim2.new, UDim2.fromOffset
local full = U(1,0,1,0)
