
PROGRAM _INIT
	(* Insert code here *)
	 
END_PROGRAM

PROGRAM _CYCLIC
	(* Insert code here *)
	
	(* --------------------------------------------------*)
	IF In_1_Start = TRUE THEN
		LED_1 := TRUE;
	ELSE
		LED_1 := FALSE;
	END_IF
	(* --------------------------------------------------*)
	
	CASE Step OF
		0: (* Warten auf Druckbefehl *)
			bPrintTrigger := In_1_Start;
				IF bPrintTrigger THEN
					bPrintTrigger := FALSE;
					Step := 10;
				END_IF

			10: (* Angeschlossene USB-Drucker suchen - Klasse 7 = Printer *)
				UsbNodeListGet_0.enable := TRUE;
				UsbNodeListGet_0.pBuffer := ADR(NodeIdList);
				UsbNodeListGet_0.bufferSize := SIZEOF(NodeIdList);
		    //	UsbNodeListGet_0.filterInterfaceClass := asusbCLASS_PRINTER; (* Alternativ 0 für alle Geräte *)
				UsbNodeListGet_0.filterInterfaceClass := 7; (* 7 = USB Printer Class, alternativ 0 für alle Geräte *)

			
				UsbNodeListGet_0.filterInterfaceSubClass := 0;
				UsbNodeListGet_0();

				IF UsbNodeListGet_0.status = 0 THEN
					IF UsbNodeListGet_0.listNodes > 0 THEN
						Step := 20;
					ELSE
						(* Kein Drucker gefunden *)
						Step := 99; 
					END_IF
				ELSIF UsbNodeListGet_0.status <> ERR_FUB_BUSY THEN
					Step := 99;
				END_IF

			20: (* Gerätenamen (ifName) des ersten gefundenen Druckers ermitteln *)
				UsbNodeGet_0.enable := TRUE;
				UsbNodeGet_0.nodeId := NodeIdList[0];
				UsbNodeGet_0.pBuffer := ADR(UsbDeviceData);
				UsbNodeGet_0.bufferSize := SIZEOF(UsbDeviceData);
				UsbNodeGet_0();

				IF UsbNodeGet_0.status = 0 THEN
					DeviceName := UsbDeviceData.ifName;
					Step := 30;
				ELSIF UsbNodeGet_0.status <> ERR_FUB_BUSY THEN
					Step := 99;
				END_IF

			30: (* Schnittstelle mit DvFrame öffnen *)
				FRM_xopen_0.enable := TRUE;
				FRM_xopen_0.device := ADR(DeviceName);
				FRM_xopen_0.mode := ADR('/PHY=USB'); (* Je nach Drucker ggf. leer lassen: ADR('') *)
				FRM_xopen_0.config := 0;
				FRM_xopen_0();

				IF FRM_xopen_0.status = 0 THEN
					Ident := FRM_xopen_0.ident;
					Step := 40;
				ELSIF FRM_xopen_0.status <> ERR_FUB_BUSY THEN
					Step := 99;
				END_IF

			40: (* Sendepuffer anfordern *)
				FRM_gbuf_0.enable := TRUE;
				FRM_gbuf_0.ident := Ident;
				FRM_gbuf_0();

				IF FRM_gbuf_0.status = 0 THEN
					SendBuffer := FRM_gbuf_0.buffer;
					SendBufferLen := FRM_gbuf_0.buflng;
            
					(* Druckdaten in den Sendepuffer kopieren *)
					brsstrcpy(SendBuffer, ADR(PrintText));
					Step := 50;
				ELSIF FRM_gbuf_0.status <> ERR_FUB_BUSY THEN
					Step := 99;
				END_IF

		50: (* Daten an Drucker senden *)
			FRM_write_0.enable := TRUE;
			FRM_write_0.ident := Ident;
			FRM_write_0.buffer := SendBuffer;
			//FRM_write_0.buflng := brsstrlen(ADR(PrintText));
			FRM_write_0.buflng := UDINT_TO_UINT(brsstrlen(ADR(PrintText)));
			FRM_write_0();

			IF FRM_write_0.status = 0 THEN
				Step := 60;
			ELSIF FRM_write_0.status <> ERR_FUB_BUSY THEN
				Step := 99;
			END_IF

		60: (* Schnittstelle wieder schließen *)
			FRM_close_0.enable := TRUE;
			FRM_close_0.ident := Ident;
			FRM_close_0();

				IF FRM_close_0.status = 0 THEN
					Step := 0; (* Fertig *)
				ELSIF FRM_close_0.status <> ERR_FUB_BUSY THEN
					Step := 99;
				END_IF

			99: (* Fehlerbehandlung *)
				(* Hier Status-Codes der Bausteine auswerten *)
				IF bPrintTrigger THEN
					Step := 0;
				END_IF

		END_CASE

	
	
		
END_PROGRAM

PROGRAM _EXIT
	(* Insert code here *)
	 
END_PROGRAM

