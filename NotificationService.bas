B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Service
Version=13.4
@EndOfDesignText@

'NotificationService
Sub Process_Globals
	Private Listener As NotificationListener
End Sub

Sub Service_Create
	Listener.Initialize("Listener")
	Log("NotificationService_Create")
End Sub

Sub Service_Start (StartingIntent As Intent)
	If Listener.HandleIntent(StartingIntent) Then Return
	Log("NotificationService_Start - Servis hazır")
End Sub

Sub Service_Destroy
	Log("NotificationService_Destroy")
End Sub

Sub Listener_NotificationPosted (SBN As StatusBarNotification)
	Try
		Dim PkgName As String = SBN.PackageName

		' Kendi bildirimlerimizi ve sistem bildirimlerini görmezden gel
		If PkgName = Application.PackageName Then Return

		Dim JNotif As JavaObject = SBN.Notification
		Dim Extras As JavaObject = JNotif.GetField("extras")

		Dim NTitle As String = ""
		Dim NText As String = ""
		Try
			NTitle = Extras.RunMethod("getString", Array As Object("android.title"))
		Catch
			NTitle = ""
		End Try
		If NTitle = "null" Then NTitle = ""
		Try
			NText = Extras.RunMethod("getString", Array As Object("android.text"))
		Catch
			NText = ""
		End Try
		If NText = "null" Then NText = ""

		If NTitle = "" And NText = "" Then
			NTitle = SBN.TickerText
			If NTitle = "null" Then NTitle = ""
		End If

		' Ana modüle haber ver (Activity kapalıyken de hata vermesin)
		Try
			Dim NotifData() As Object = Array As Object(PkgName, NTitle, NText)
			CallSubDelayed2(Main, "OnNewNotification", NotifData)
		Catch
			Log("Main henüz hazır değil, bildirim atlandı: " & PkgName)
		End Try
	Catch
		Log("Listener_NotificationPosted hata: " & LastException.Message)
	End Try
End Sub

Sub Listener_NotificationRemoved (SBN As StatusBarNotification)
	' Şu an için kaldırılan bildirimlerle bir işlem yapılmıyor.
End Sub
