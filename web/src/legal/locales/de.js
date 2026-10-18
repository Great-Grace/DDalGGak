// German translation of the English policies. The English version prevails (see `notice`).
export default ({ seller, price, updated, supportEmail }) => {
  const contact = supportEmail ? `${supportEmail} / ` : ''
  return {
    back: '← Zurück zu DDalGGak',
    updated: `Zuletzt aktualisiert: ${updated}`,
    language: 'Sprache',
    notice: 'Diese Übersetzung dient lediglich Ihrer Information. Im Falle von Abweichungen von der englischen Fassung ist die englische Fassung maßgeblich.',
    terms: {
      title: 'Nutzungsbedingungen',
      sections: [
        ['Verkäufer', `DDalGGak (die „App“) wird von ${seller} (dem „Verkäufer“) entwickelt und verkauft.`],
        ['Autorisierter Händler (Merchant of Record)', 'Unser Bestellprozess wird von unserem Online-Wiederverkäufer Paddle.com abgewickelt. Paddle.com ist der autorisierte Händler (Merchant of Record) für alle unsere Bestellungen. Paddle übernimmt alle Kundendienstanfragen und wickelt Rückgaben ab. Die Checkout-Käuferbedingungen von Paddle (paddle.com/legal/checkout-buyer-terms) gelten ebenfalls für Ihren Kauf.'],
        ['Produkt und Preis', `Die App ist eine Software für macOS und Windows, die gegen eine einmalige Zahlung von ${price} (ggf. zzgl. Steuern) verkauft wird; ein Kauf beinhaltet beide Versionen. Es handelt sich nicht um ein Abonnement und es fallen keine weiteren Gebühren an.`],
        ['Lizenz', 'Sie dürfen die App auf von Ihnen genutzten Macs und Windows-PCs für persönliche oder kommerzielle Zwecke ohne zeitliche Begrenzung installieren und verwenden. Es ist Ihnen nicht gestattet, die App oder den Download weiterzuverkaufen, weiterzuverbreiten oder mit anderen zu teilen.'],
        ['Systemvoraussetzungen', 'Die Mac-Version läuft unter macOS 14 Sonoma oder neuer auf Macs mit Apple Silicon (M1 oder neuer); die Windows-Version läuft unter 64-Bit- (x64) Windows 10 oder 11. Die App besitzt keine Codesignatur von Apple oder Microsoft, daher erfordert der erste Start Ihre Zustimmung. Auf dem Mac wird die Berechtigung „Eingabeüberwachung“ benötigt (auf manchen Systemen auch „Bedienungshilfen“), um Töne abzuspielen.'],
        ['Updates', 'Neue Versionen können an die beim Kauf angegebene E-Mail-Adresse angekündigt werden; bestimmte Funktionen oder ein fester Update-Zeitraum werden jedoch nicht garantiert. Die App enthält keinen automatischen Updater.'],
        ['Rückerstattung', 'Sie können innerhalb von 14 Tagen nach dem Kauf ohne Angabe von Gründen eine vollständige Rückerstattung erhalten. Einzelheiten finden Sie in der Rückerstattungsrichtlinie.'],
        ['Haftungsausschluss', 'Die App wird „wie besehen“ („as is“) bereitgestellt. Soweit gesetzlich zulässig, haftet der Verkäufer nicht für mittelbare oder beiläufig entstandene Schäden, und die Gesamthaftung des Verkäufers ist auf den von Ihnen gezahlten Betrag beschränkt. Ihre gesetzlichen Verbraucherrechte bleiben hiervon unberührt.'],
        ['Kontakt', `Wenden Sie sich an ${contact}den Paddle-Bestellsupport unter paddle.net.`],
      ],
    },
    privacy: {
      title: 'Datenschutzerklärung',
      sections: [
        ['Verantwortlicher', `Diese Richtlinie gilt für die von ${seller} betriebene DDalGGak-Website sowie die macOS- und Windows-Apps.`],
        ['Was die App verarbeitet', 'Um Töne abzuspielen, verarbeitet die App auf Ihrem Computer ausschließlich das Signal, dass eine Taste gedrückt wurde (den Tastencode). Eingegebene Zeichen, Tastenanschlagsprotokolle, Zwischenablage, Bildschirminhalte oder Fenstertitel werden weder gespeichert noch übertragen. Es werden lediglich Einstellungen wie der ausgewählte Schalter und die Lautstärke unter ~/Library/Application Support/DDalGGak auf dem Mac oder %APPDATA%\\DDalGGak unter Windows gespeichert. Die App verfügt über keinerlei Netzwerkfunktionen, Analysen, Werbung oder Fehlerberichterstattung.'],
        ['Website', 'Diese Website setzt keine eigenen Cookies und verwendet keine Analysetools. Durch Klicken auf den Kaufen-Button wird der Checkout von Paddle (Paddle.js) geladen, der Cookies zur Zahlungsabwicklung und Betrugsprävention verwenden kann. Lediglich Ihre Sprachauswahl wird im localStorage Ihres Browsers gespeichert. Web-Schriftarten werden von Google Fonts geladen, wodurch Google Verbindungsdaten wie Ihre IP-Adresse erfassen kann.'],
        ['Zahlungen', 'Zahlungen werden von Paddle verarbeitet, dem autorisierten Händler (Merchant of Record). Paddle erhebt Rechnungsdaten wie Name, E-Mail-Adresse, Zahlungsmethode und Land und verarbeitet diese gemäß seiner Datenschutzerklärung (paddle.com/legal/privacy). Der Verkäufer erhält von Paddle Ihre E-Mail-Adresse und Bestelldaten zur Auftragsbestätigung und Kundenbetreuung und speichert diese in einer Datenbank bei unserem Hosting-Anbieter Cloudflare; der Verkäufer erhält niemals Ihre Kartennummer. Beim Download wird die Bestell-ID bei Paddle überprüft, um die Zahlung zu bestätigen, und der kaufende Browser speichert die Bestell-ID im localStorage, damit Sie die Datei erneut herunterladen können.'],
        ['Nutzung und Speicherung', 'Die E-Mail-Adresse und Bestelldaten des Käufers werden ausschließlich zur Bestätigung von Bestellungen, zur Ankündigung von Downloads und Updates, für den Kundensupport, zur Abwicklung von Rückerstattungen und zur Erfüllung gesetzlicher Pflichten verwendet. Sie werden niemals verkauft und nach Ablauf gesetzlicher Aufbewahrungsfristen gelöscht.'],
        ['Ihre Rechte', `Um auf Ihre Daten zuzugreifen, diese zu berichtigen oder zu löschen, wenden Sie sich an ${contact}den Paddle-Bestellsupport unter paddle.net.`],
      ],
    },
    refund: {
      title: 'Rückerstattungsrichtlinie',
      sections: [
        ['14-tägige Geld-zurück-Garantie', 'Sie können innerhalb von 14 Tagen nach dem Kauf ohne Angabe von Gründen eine vollständige Rückerstattung anfordern.'],
        ['Antragstellung', `Suchen Sie Ihre Bestellung auf paddle.net und fordern Sie eine Rückerstattung an, oder nutzen Sie den Link in Ihrer Bestätigungs-E-Mail.${supportEmail ? ` Sie können sich auch per E-Mail an ${supportEmail} wenden.` : ''}`],
        ['Abwicklung', 'Rückerstattungen werden von Paddle, dem autorisierten Händler (Merchant of Record), über Ihre ursprüngliche Zahlungsmethode vorgenommen. Je nach Bank oder Kartenaussteller kann es einige Tage dauern, bis der Betrag gutgeschrieben wird.'],
        ['Nach 14 Tagen', 'Sollte die App auf einem unterstützten System (macOS 14+ auf Apple Silicon oder 64-Bit-Windows 10/11) nach Ablauf von 14 Tagen nicht mehr funktionieren, schreiben Sie an den Support; wir prüfen jeden Fall individuell.'],
      ],
    },
  }
}
