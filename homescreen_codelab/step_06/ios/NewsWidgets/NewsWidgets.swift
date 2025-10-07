// Asegúrate de que este import esté presente en la parte superior del archivo:
import CoreText // Necesario para CTFontManager...

// ... (Las estructuras NewsArticleEntry y Provider van arriba)

// View that holds the contents of the widget
struct NewsWidgetsEntryView : View {
    var entry: Provider.Entry
    
    // Nueva: Agrega la función auxiliar para obtener la ruta de acceso a los recursos de Flutter.
    var bundle: URL {
        let bundle = Bundle.main
        if bundle.bundleURL.pathExtension == "appex" {
            // Peel off two directory levels - MY_APP.app/PlugIns/MY_APP_EXTENSION.appex
            var url = bundle.bundleURL.deletingLastPathComponent().deletingLastPathComponent()
            url.append(component: "Frameworks/App.framework/flutter_assets")
            return url
        }
        return bundle.bundleURL
    }
    
    // Nueva: Agrega el inicializador para registrar la fuente.
    init(entry: Provider.Entry){
       self.entry = entry
       CTFontManagerRegisterFontsForURL(bundle.appending(path: "/fonts/Chewy-Regular.ttf") as CFURL, CTFontManagerScope.process, nil)
    }

    var body: some View {
      VStack {
        // Actualiza esta línea para usar la fuente personalizada "Chewy"
        Text(entry.title).font(Font.custom("Chewy", size: 13)) 
        Text(entry.description)
      }
    }
}

// ... (El resto del código de NewsWidgets.swift va abajo)