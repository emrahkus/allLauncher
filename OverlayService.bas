B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Service
Version=13.4
@EndOfDesignText@
'Service module: OverlayService
Sub Process_Globals
	Dim RootView As JavaObject
	Dim FrameIV As JavaObject
	Dim TextTV As JavaObject
	Dim WinMgr As JavaObject
	Dim IsOverlayActive As Boolean
	Dim FlashTimer As Timer
	Dim FlashPhase As Int
	Dim FlashColor As Int
	Dim FlashThick As Int
	Dim EffectKind As Int
	Dim AnimType As Int
	Dim AppName As String
	Dim NotifText As String
	Dim AutoDismissTimer As Timer
	Dim AnimTimer As Timer
	Dim CurrentAnimPhase As Int
	Dim ScrW As Int
	Dim ScrH As Int
End Sub

Sub Service_Create
	IsOverlayActive = False
	FlashPhase = 0
	CurrentAnimPhase = 0
	AppName = ""
	NotifText = ""
	FlashColor = Colors.ARGB(255, 0, 200, 255)
	FlashThick = 10
	EffectKind = 0
	AnimType = 1
	ScrW = 0
	ScrH = 0
	FlashTimer.Initialize("FlashTimer", 400)
	FlashTimer.Enabled = False
	AutoDismissTimer.Initialize("AutoDismissTimer", 8000)
	AutoDismissTimer.Enabled = False
	AnimTimer.Initialize("AnimTimer", 50)
	AnimTimer.Enabled = False
End Sub

Sub Service_Start (StartingIntent As Intent)
End Sub

' Ana modülden CallSubDelayed2 ile çağrılan wrapper (parametreler Object dizisinde)
Sub ShowSystemOverlay(Params() As Object)
	If Params.Length >= 4 Then
		AppName = Params(0)
		NotifText = Params(1)
		FlashColor = Params(2)
		FlashThick = Params(3)
	End If
	ShowSystemOverlayStart
End Sub

Sub Service_Destroy
	HideOverlayInternal
End Sub

Sub ShowSystemOverlayStart
	Try
		If IsOverlayActive Then HideOverlayInternal
		Dim JO_Ctx As JavaObject
		JO_Ctx.InitializeContext
		WinMgr = JO_Ctx.RunMethod("getSystemService", Array As Object("window"))
		Dim JO_DM As JavaObject
		JO_DM.InitializeNewInstance("android.util.DisplayMetrics", Null)
		Dim JO_Disp As JavaObject = WinMgr.RunMethod("getDefaultDisplay", Null)
		JO_Disp.RunMethod("getMetrics", Array(JO_DM))
		ScrW = JO_DM.GetField("widthPixels")
		ScrH = JO_DM.GetField("heightPixels")
		RootView.InitializeNewInstance("android.widget.FrameLayout", Array As Object(JO_Ctx))
		FrameIV.InitializeNewInstance("android.widget.ImageView", Array As Object(JO_Ctx))
		Dim JO_LP1 As JavaObject
		JO_LP1.InitializeNewInstance("android.widget.FrameLayout$LayoutParams", Array As Object(-1, -1))
		RootView.RunMethod("addView", Array As Object(FrameIV, JO_LP1))
		TextTV.InitializeNewInstance("android.widget.TextView", Array As Object(JO_Ctx))
		Dim InfoStr As String
		If NotifText.Length > 0 Then
			InfoStr = AppName & ": " & NotifText
		Else
			InfoStr = AppName
		End If
		TextTV.RunMethod("setText", Array As Object(InfoStr))
		TextTV.RunMethod("setTextColor", Array As Object(Colors.White))
		TextTV.RunMethod("setTextSize", Array As Object(18.0))
		TextTV.RunMethod("setGravity", Array As Object(17))
		TextTV.RunMethod("setMaxLines", Array As Object(3))
		Dim JO_BG As JavaObject
		JO_BG.InitializeNewInstance("android.graphics.drawable.GradientDrawable", Null)
		JO_BG.RunMethod("setColor", Array As Object(Colors.ARGB(200, 0, 0, 0)))
		JO_BG.RunMethod("setCornerRadius", Array As Object(16.0))
		TextTV.RunMethod("setBackground", Array As Object(JO_BG))
		TextTV.RunMethod("setPadding", Array As Object(48, 36, 48, 36))
		Dim JO_LP2 As JavaObject
		JO_LP2.InitializeNewInstance("android.widget.FrameLayout$LayoutParams", Array As Object(-1, -2))
		JO_LP2.SetField("gravity", 17)
		Dim M As Int = 40dip
		JO_LP2.RunMethod("setMargins", Array As Object(M, 0, M, 0))
		RootView.RunMethod("addView", Array As Object(TextTV, JO_LP2))
		Dim JO_WLP As JavaObject
		JO_WLP.InitializeNewInstance("android.view.WindowManager$LayoutParams", Null)
		Dim JO_Ref As Reflector
		Dim SDK As Int = JO_Ref.GetStaticField("android.os.Build$VERSION", "SDK_INT")
		If SDK >= 26 Then
			JO_WLP.SetField("type", 2038)
		Else
			JO_WLP.SetField("type", 2003)
		End If
		JO_WLP.SetField("flags", Bit.Or(40, Bit.Or(8, Bit.Or(524288, 262144))))
		JO_WLP.SetField("format", -3)
		JO_WLP.SetField("width", -1)
		JO_WLP.SetField("height", -1)
		JO_WLP.SetField("gravity", 51)
		WinMgr.RunMethod("addView", Array As Object(RootView, JO_WLP))
		IsOverlayActive = True
		DrawOverlayEffect
		If EffectKind = 0 Then
			FlashPhase = 0
			FlashTimer.Enabled = True
		Else
			CurrentAnimPhase = 0
			AnimTimer.Enabled = True
		End If
		AutoDismissTimer.Enabled = True
	Catch
		Log("ShowSystemOverlayStart hata: " & LastException.Message)
	End Try
End Sub

Sub HideOverlayInternal
	Try
		FlashTimer.Enabled = False
		AutoDismissTimer.Enabled = False
		AnimTimer.Enabled = False
		If IsOverlayActive And RootView.IsInitialized Then
			WinMgr.RunMethod("removeView", Array As Object(RootView))
			IsOverlayActive = False
		End If
	Catch
	End Try
End Sub

Sub DrawOverlayEffect
	Try
		If ScrW < 1 Then ScrW = 1080
		If ScrH < 1 Then ScrH = 1920
		Dim Bmp As Bitmap
		Bmp.InitializeMutable(ScrW, ScrH)
		Dim Cvs As Canvas
		Cvs.Initialize2(Bmp)
		Dim T As Int = FlashThick
		If T < 1 Then T = 10
		Dim CR As Int = Bit.ShiftRight(Bit.And(FlashColor, 0xFF0000), 16)
		Dim CG As Int = Bit.ShiftRight(Bit.And(FlashColor, 0xFF00), 8)
		Dim CB As Int = Bit.And(FlashColor, 0xFF)
		If EffectKind = 0 Then
			Dim CA As Int = 120 + (FlashPhase Mod 4) * 34
			If CA > 255 Then CA = 255
			Dim Clr As Int = Colors.ARGB(CA, CR, CG, CB)
			Dim R As Rect
			R.Initialize(0, 0, ScrW, T) : Cvs.DrawRect(R, Clr, True, 0)
			R.Initialize(0, ScrH - T, ScrW, ScrH) : Cvs.DrawRect(R, Clr, True, 0)
			R.Initialize(0, 0, T, ScrH) : Cvs.DrawRect(R, Clr, True, 0)
			R.Initialize(ScrW - T, 0, ScrW, ScrH) : Cvs.DrawRect(R, Clr, True, 0)
		Else
			Select AnimType
				Case 1
					Dim FA As Int = Abs((CurrentAnimPhase Mod 10) - 5) * 51
					If FA > 255 Then FA = 255
					Dim FClr As Int = Colors.ARGB(FA, CR, CG, CB)
					Dim FR As Rect
					FR.Initialize(0, 0, ScrW, ScrH) : Cvs.DrawRect(FR, FClr, False, T)
				Case 2
					Dim SP As Int = (CurrentAnimPhase Mod 20) * (ScrH / 20)
					Dim SClr As Int = Colors.ARGB(160, CR, CG, CB)
					Dim SR As Rect
					SR.Initialize(0, SP, ScrW, SP + T) : Cvs.DrawRect(SR, SClr, True, 0)
					SR.Initialize(0, ScrH - SP - T, ScrW, ScrH - SP) : Cvs.DrawRect(SR, SClr, True, 0)
				Case 3
					Dim BO As Int = Abs((CurrentAnimPhase Mod 12) - 6) * T
					Dim BClr As Int = Colors.ARGB(200, CR, CG, CB)
					Dim BR As Rect
					BR.Initialize(ScrW / 2 - 120dip - BO, ScrH / 2 - 80dip - BO, ScrW / 2 + 120dip + BO, ScrH / 2 + 80dip + BO) : Cvs.DrawRect(BR, BClr, False, T)
				Case 4
					Dim RP As Int = CurrentAnimPhase Mod 8
					Dim RClr As Int = Colors.ARGB(220, CR, CG, CB)
					Dim CSz As Int = 100dip
					Dim RR As Rect
					If RP < 2 Then
						RR.Initialize(0, 0, CSz, T) : Cvs.DrawRect(RR, RClr, True, 0)
						RR.Initialize(0, 0, T, CSz) : Cvs.DrawRect(RR, RClr, True, 0)
					Else If RP < 4 Then
						RR.Initialize(ScrW - CSz, 0, ScrW, T) : Cvs.DrawRect(RR, RClr, True, 0)
						RR.Initialize(ScrW - T, 0, ScrW, CSz) : Cvs.DrawRect(RR, RClr, True, 0)
					Else If RP < 6 Then
						RR.Initialize(ScrW - CSz, ScrH - T, ScrW, ScrH) : Cvs.DrawRect(RR, RClr, True, 0)
						RR.Initialize(ScrW - T, ScrH - CSz, ScrW, ScrH) : Cvs.DrawRect(RR, RClr, True, 0)
					Else
						RR.Initialize(0, ScrH - T, CSz, ScrH) : Cvs.DrawRect(RR, RClr, True, 0)
						RR.Initialize(0, ScrH - CSz, T, ScrH) : Cvs.DrawRect(RR, RClr, True, 0)
					End If
			End Select
		End If
		FrameIV.RunMethod("setImageBitmap", Array As Object(Bmp))
	Catch
	End Try
End Sub

Sub FlashTimer_Tick
	FlashPhase = FlashPhase + 1
	DrawOverlayEffect
End Sub

Sub AnimTimer_Tick
	CurrentAnimPhase = CurrentAnimPhase + 1
	DrawOverlayEffect
End Sub

Sub AutoDismissTimer_Tick
	AutoDismissTimer.Enabled = False
	HideOverlayInternal
End Sub