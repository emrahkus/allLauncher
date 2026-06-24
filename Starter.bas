B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Service
Version=9.9
@EndOfDesignText@

'Starter
#StartAtBoot: True
Sub Process_Globals
	' NB ana modüle taşındı
End Sub

Sub Service_Create
	Log("Starter_Create")
End Sub

Sub Service_Start (StartingIntent As Intent)
	Try
		StartService(NotificationService)
	Catch
		Log("NotificationService başlatılamadı: " & LastException.Message)
	End Try
	Log("Starter_Start - Servis hazır")
	StopService(Me)
End Sub

Sub Service_Destroy
	Log("Starter_Destroy")
End Sub
