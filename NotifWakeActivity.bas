B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Activity
Version=13.4
@EndOfDesignText@
'Activity module: NotifWakeActivity
#Region  Activity Attributes
    #FullScreen: True
    #IncludeTitle: False
#End Region

Sub Process_Globals
    Dim WakeLock As JavaObject
    Dim AutoCloseTimer As Timer
    Dim AnimTimer As Timer
    Dim AnimPhase As Int
End Sub

Sub Globals
    Dim BGPanel As Panel
    Dim InfoPanel As Panel
    Dim AppNameLabel As Label
    Dim MessageLabel As Label
    Dim CloseButton As Button
    Dim FrameOverlay As Panel
    Dim NotifAppName As String
    Dim NotifMessage As String
    Dim FrameColor As Int
    Dim FrameThickness As Int
    Dim EffectKind As Int
    Dim AnimType As Int
End Sub

Sub Activity_Create(FirstTime As Boolean)
	' ═══ INTENT EXTRAS'TAN OKU (DB YOK) ═══
	Dim SI As Intent = Activity.GetStartingIntent
	NotifAppName = SI.GetExtra("app_name")
	If NotifAppName = "" Or NotifAppName = "null" Then NotifAppName = "Bildirim"
	NotifMessage = SI.GetExtra("notif_text")
	If NotifMessage = "null" Then NotifMessage = ""
	FrameColor = SI.GetExtra("frame_color")
	If FrameColor = 0 Then FrameColor = Colors.ARGB(255, 0, 200, 255)
	FrameThickness = SI.GetExtra("frame_thick")
	If FrameThickness = 0 Then FrameThickness = 10
	EffectKind = SI.GetExtra("effect_kind")
	AnimType = SI.GetExtra("anim_type")
	If AnimType = 0 Then AnimType = 1

	' Kilit ekranı üzerinde göster
	Dim JO As JavaObject = Activity
	Dim Win As JavaObject = JO.RunMethod("getWindow", Null)
	Win.RunMethod("addFlags", Array As Object(Bit.Or(8388608, Bit.Or(2097152, 128))))

	' Ekranı uyandır
	Try
		Dim Ctx As JavaObject
		Ctx.InitializeContext
		Dim PM2 As JavaObject = Ctx.RunMethod("getSystemService", Array As Object("power"))
		WakeLock = PM2.RunMethod("newWakeLock", Array As Object(27, "AP16:NotifWake"))
		WakeLock.RunMethod("acquire", Array As Object(12000))
	Catch
		Log("WakeLock hata: " & LastException.Message)
	End Try

	' Siyah arka plan
	BGPanel.Initialize("")
	BGPanel.Color = Colors.Black
	Activity.AddView(BGPanel, 0, 0, 100%x, 100%y)

	' Bilgi paneli
	Dim PW As Int = 90%x
	Dim PH As Int = 200dip
	Dim PX As Int = (100%x - PW) / 2
	Dim PY As Int = 100%y / 2 - PH

	InfoPanel.Initialize("")
	InfoPanel.Color = Colors.ARGB(200, 15, 15, 25)
	Activity.AddView(InfoPanel, PX, PY, PW, PH)

	' Uygulama adı
	AppNameLabel.Initialize("")
	AppNameLabel.Text = NotifAppName
	AppNameLabel.TextSize = 22
	AppNameLabel.TextColor = Colors.ARGB(255, 100, 200, 255)
	AppNameLabel.Gravity = Gravity.CENTER
	AppNameLabel.SingleLine = True
	InfoPanel.AddView(AppNameLabel, 16dip, 20dip, PW - 32dip, 40dip)

	' Ayırıcı
	Dim Div As Panel
	Div.Initialize("")
	Div.Color = Colors.ARGB(80, 100, 200, 255)
	InfoPanel.AddView(Div, 20dip, 68dip, PW - 40dip, 1dip)

	' Mesaj
	MessageLabel.Initialize("")
	MessageLabel.Text = NotifMessage
	MessageLabel.TextSize = 16
	MessageLabel.TextColor = Colors.White
	MessageLabel.Gravity = Bit.Or(Gravity.LEFT, Gravity.TOP)
	MessageLabel.SingleLine = False
	InfoPanel.AddView(MessageLabel, 16dip, 80dip, PW - 32dip, PH - 140dip)

	' Kapat
	CloseButton.Initialize("CloseWakeBtn")
	CloseButton.Text = "X Kapat"
	CloseButton.TextSize = 14
	CloseButton.TextColor = Colors.White
	CloseButton.Color = Colors.ARGB(100, 200, 50, 50)
	InfoPanel.AddView(CloseButton, PW - 100dip, PH - 44dip, 84dip, 34dip)

	' Çerçeve overlay
	FrameOverlay.Initialize("")
	FrameOverlay.Color = Colors.Transparent
	Activity.AddView(FrameOverlay, 0, 0, 100%x, 100%y)
	FrameOverlay.BringToFront

	AnimPhase = 0
	DrawNotifFrame

	AnimTimer.Initialize("WakeAnimTimer", 350)
	AnimTimer.Enabled = True

	AutoCloseTimer.Initialize("WakeAutoClose", 10000)
	AutoCloseTimer.Enabled = True
End Sub
Sub Activity_Resume
End Sub

Sub Activity_Pause(UserClosed As Boolean)
    ReleaseWakeLock
    AnimTimer.Enabled = False
    AutoCloseTimer.Enabled = False
End Sub

Sub Activity_KeyPress(KeyCode As Int) As Boolean
    If KeyCode = KeyCodes.KEYCODE_BACK Then
        CloseWakeScreen
        Return True
    End If
    Return False
End Sub

Sub AcquireWakeLock
    Try
        Dim Context As JavaObject
        Context.InitializeContext
        Dim PM As JavaObject = Context.RunMethod("getSystemService", Array As Object("power"))
        WakeLock = PM.RunMethod("newWakeLock", Array As Object(27, "AP16:NotifWake"))
        WakeLock.RunMethod("acquire", Array As Object(12000))
    Catch
        Log("AcquireWakeLock hata: " & LastException.Message)
    End Try
End Sub

Sub ReleaseWakeLock
    Try
        If WakeLock.IsInitialized Then
            Dim IsHeld As Boolean = WakeLock.RunMethod("isHeld", Null)
            If IsHeld Then WakeLock.RunMethod("release", Null)
        End If
    Catch
    End Try
End Sub

Sub DrawNotifFrame
    Try
        Dim W As Int = 100%x
        Dim H As Int = 100%y
        If W < 1 Then W = 1080
        If H < 1 Then H = 1920
        Dim T As Int = FrameThickness
        If T < 1 Then T = 10

        Dim CR As Int = Bit.ShiftRight(Bit.And(FrameColor, 0xFF0000), 16)
        Dim CG As Int = Bit.ShiftRight(Bit.And(FrameColor, 0xFF00), 8)
        Dim CB As Int = Bit.And(FrameColor, 0xFF)

        Dim Bmp As Bitmap
        Bmp.InitializeMutable(W, H)
        Dim Cvs As Canvas
        Cvs.Initialize2(Bmp)

        If EffectKind = 0 Then
            Dim Alpha As Int = 100 + (AnimPhase Mod 5) * 30
            If Alpha > 255 Then Alpha = 255
            Dim C As Int = Colors.ARGB(Alpha, CR, CG, CB)
            Dim R As Rect
            R.Initialize(0, 0, W, T) : Cvs.DrawRect(R, C, True, 0)
            R.Initialize(0, H - T, W, H) : Cvs.DrawRect(R, C, True, 0)
            R.Initialize(0, 0, T, H) : Cvs.DrawRect(R, C, True, 0)
            R.Initialize(W - T, 0, W, H) : Cvs.DrawRect(R, C, True, 0)
        Else
            Select AnimType
                Case 1
                    Dim FA As Int = Abs((AnimPhase Mod 10) - 5) * 51
                    If FA > 255 Then FA = 255
                    Dim FC As Int = Colors.ARGB(FA, CR, CG, CB)
                    Dim FR As Rect
                    FR.Initialize(0, 0, W, H)
                    Cvs.DrawRect(FR, FC, False, T)
                Case 2
                    Dim SPos As Int = (AnimPhase Mod 20) * (H / 20)
                    Dim SC As Int = Colors.ARGB(160, CR, CG, CB)
                    Dim SR As Rect
                    SR.Initialize(0, SPos, W, SPos + T) : Cvs.DrawRect(SR, SC, True, 0)
                    SR.Initialize(0, H - SPos - T, W, H - SPos) : Cvs.DrawRect(SR, SC, True, 0)
                Case 3
                    Dim BOff As Int = Abs((AnimPhase Mod 12) - 6) * T
                    Dim BC As Int = Colors.ARGB(200, CR, CG, CB)
                    Dim BR As Rect
                    BR.Initialize(W / 2 - 120dip - BOff, H / 2 - 80dip - BOff, _
                                  W / 2 + 120dip + BOff, H / 2 + 80dip + BOff)
                    Cvs.DrawRect(BR, BC, False, T)
                Case 4
                    Dim RP As Int = AnimPhase Mod 8
                    Dim RC As Int = Colors.ARGB(220, CR, CG, CB)
                    Dim CSz As Int = 100dip
                    Dim RR As Rect
                    If RP < 2 Then
                        RR.Initialize(0, 0, CSz, T) : Cvs.DrawRect(RR, RC, True, 0)
                        RR.Initialize(0, 0, T, CSz) : Cvs.DrawRect(RR, RC, True, 0)
                    Else If RP < 4 Then
                        RR.Initialize(W - CSz, 0, W, T) : Cvs.DrawRect(RR, RC, True, 0)
                        RR.Initialize(W - T, 0, W, CSz) : Cvs.DrawRect(RR, RC, True, 0)
                    Else If RP < 6 Then
                        RR.Initialize(W - CSz, H - T, W, H) : Cvs.DrawRect(RR, RC, True, 0)
                        RR.Initialize(W - T, H - CSz, W, H) : Cvs.DrawRect(RR, RC, True, 0)
                    Else
                        RR.Initialize(0, H - T, CSz, H) : Cvs.DrawRect(RR, RC, True, 0)
                        RR.Initialize(0, H - CSz, T, H) : Cvs.DrawRect(RR, RC, True, 0)
                    End If
            End Select
        End If

        FrameOverlay.SetBackgroundImage(Bmp)
    Catch
        Log("DrawNotifFrame hata: " & LastException.Message)
    End Try
End Sub

Sub WakeAnimTimer_Tick
    AnimPhase = AnimPhase + 1
    DrawNotifFrame
End Sub

Sub WakeAutoClose_Tick
    CloseWakeScreen
End Sub

Sub CloseWakeBtn_Click
    CloseWakeScreen
End Sub

Sub CloseWakeScreen
    ReleaseWakeLock
    AnimTimer.Enabled = False
    AutoCloseTimer.Enabled = False
    Activity.Finish
End Sub
