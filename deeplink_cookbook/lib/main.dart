4. Envía datos de tu app de Flutter al widget de la pantalla principal
Puedes personalizar el widget básico de la pantalla principal que creaste. Actualizar el widget de la pantalla principal para mostrar el titular y el resumen de un artículo de noticias La siguiente captura de pantalla muestra un ejemplo del widget de la pantalla de inicio con un título y un resumen.

acb90343a3e51b6d.png

Para pasar datos entre tu app y el widget de la pantalla principal, debes escribir código nativo y de Dart. En esta sección, se divide este proceso en tres partes:

Escribir código de Dart en tu app de Flutter que pueda usar tanto en Android como en iOS
Cómo agregar funcionalidad nativa de iOS
Cómo agregar funcionalidad nativa de Android
Usa grupos de apps para iOS
Para compartir datos entre una aplicación superior para iOS y una extensión de widget, ambos destinos deben pertenecer al mismo grupo de aplicaciones. Para obtener más información sobre los grupos de apps, consulta la documentación sobre grupos de apps de Apple.

Nota: Para agregar un grupo de aplicaciones, debes acceder a tu cuenta de desarrollador de Apple.

Actualiza el identificador de paquete:
En Xcode, ve a la configuración de tu destino. En la sección Signing & En la pestaña Capacidades, verifica que tu equipo y el identificador de paquete estén configurados.

Agrega el grupo de apps a ambos, el objetivo Runner y el objetivo NewsWidgetExtension en Xcode:
Selecciona + Capacidad -> Grupos de apps y agrega uno nuevo. Repite el proceso para el objetivo del ejecutor (app superior) y el destino del widget.

135e1a8c4652dac.png

Nota: El identificador de paquete de tu widget debe usar el identificador de paquete de la app superior como prefijo.

Agrega el código Dart
Tanto las apps para iOS como las de Android pueden compartir datos con una app de Flutter de diferentes maneras.Para comunicarte con estas apps, aprovecha la tienda local key/value del dispositivo. iOS llama a esta tienda UserDefaults, mientras que Android lo llama SharedPreferences. El paquete home_widget une estas APIs para simplificar el guardado de datos en cualquiera de las plataformas y permite que los widgets de la pantalla principal extraigan datos actualizados.

707ae86f6650ac55.png

Los datos del título y la descripción provienen del archivo news_data.dart. Este archivo contiene datos ficticios y una clase de datos NewsArticle.

lib/news_data.dart

class NewsArticle {
  final String title;
  final String description;
  final String? articleText;

  NewsArticle({
    required this.title,
    required this.description,
    this.articleText = loremIpsum,
  });
}
Cómo actualizar los valores del título y la descripción
Para agregar la funcionalidad que te permite actualizar el widget de la pantalla principal desde tu app creada con Flutter, navega al archivo lib/home_screen.dart. Reemplaza el contenido del archivo con el siguiente código. Luego, reemplaza <YOUR APP GROUP> por el identificador de tu grupo de apps.

lib/home_screen.dart

import 'package:flutter/material.dart';
import 'package:home_widget/home_widget.dart';             // Add this import

import 'article_screen.dart';
import 'news_data.dart';

// TODO: Replace with your App Group ID
const String appGroupId = '<YOUR APP GROUP>';              // Add from here
const String iOSWidgetName = 'NewsWidgets';
const String androidWidgetName = 'NewsWidget';             // To here.

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});
  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

void updateHeadline(NewsArticle newHeadline) {             // Add from here
  // Save the headline data to the widget
  HomeWidget.saveWidgetData<String>('headline_title', newHeadline.title);
  HomeWidget.saveWidgetData<String>(
      'headline_description', newHeadline.description);
  HomeWidget.updateWidget(
    iOSName: iOSWidgetName,
    androidName: androidWidgetName,
  );
}                                                          // To here.

class _MyHomePageState extends State<MyHomePage> {

  @override                                                // Add from here
  void initState() {
    super.initState();

    HomeWidget.setAppGroupId(appGroupId);

    // Mock read in some data and update the headline
    final newHeadline = getNewsStories()[0];
    updateHeadline(newHeadline);
  }                                                        // To here.

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
            title: const Text('Top Stories'),
            centerTitle: false,
            titleTextStyle: const TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.bold,
                color: Colors.black)),
        body: ListView.separated(
          separatorBuilder: (context, idx) {
            return const Divider();
          },
          itemCount: getNewsStories().length,
          itemBuilder: (context, idx) {
            final article = getNewsStories()[idx];
            return ListTile(
              key: Key('$idx ${article.hashCode}'),
              title: Text(article.title!),
              subtitle: Text(article.description!),
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) {
                      return ArticleScreen(article: article);
                    },
                  ),
                );
              },
            );
          },
        ));
  }
}
La función updateHeadline guarda los pares clave-valor en el almacenamiento local de tu dispositivo. La clave headline_title contiene el valor de newHeadline.title. La clave headline_description contiene el valor de newHeadline.description. La función también notifica a la plataforma nativa que se pueden recuperar y renderizar nuevos datos para los widgets de la pantalla de inicio.

Modifica el elementofloatActionButton
Llama a la función updateHeadline cuando presiones floatingActionButton, como se muestra a continuación:

lib/article_screen.dart

// New: import the updateHeadline function
import 'home_screen.dart';

...

floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('Updating home screen widget...'),
          ));
          // New: call updateHeadline
          updateHeadline(widget.article);
        },
        label: const Text('Update Homescreen'),
      ),
...
Con este cambio, cuando un usuario presiona el botón Update Headline desde la página de un artículo, se actualizan los detalles del widget de la pantalla principal.

Nota: Si estas claves existen en el almacenamiento local de tu dispositivo, este widget reemplaza el valor actual por el nuevo.

Actualiza el código de iOS para mostrar los datos del artículo
Para actualizar el widget de la pantalla principal para iOS, usa Xcode.

Abre el archivo NewsWidgets.swift en Xcode:

Configura TimelineEntry.
Reemplaza la struct SimpleEntry por el siguiente código:

ios/NewsWidgets/NewsWidgets.swift

// The date and any data you want to pass into your app must conform to TimelineEntry
struct NewsArticleEntry: TimelineEntry {
    let date: Date
    let title: String
    let description:String
}
Esta struct NewsArticleEntry define los datos entrantes que se pasarán al widget de la pantalla principal cuando se actualice. El tipo TimelineEntry requiere un parámetro de fecha.Para obtener más información sobre el protocolo TimelineEntry, consulta la documentación de TimeEntry de Apple.

Edita el objeto View que muestra el contenido.
Modifica el widget de la pantalla principal para que muestre el título y la descripción del artículo de noticias en lugar de la fecha. Para mostrar texto en SwiftUI, usa la vista Text. Para apilar vistas una encima de la otra en SwiftUI, usa la vista VStack.

Reemplaza la vista NewsWidgetEntryView generada por el siguiente código:

ios/NewsWidgets/NewsWidgets.swift

//View that holds the contents of the widget
struct NewsWidgetsEntryView : View {
    var entry: Provider.Entry

    var body: some View {
      VStack {
        Text(entry.title)
        Text(entry.description)
      }
    }
}
Edita el proveedor para indicarle al widget de la pantalla principal cuándo y cómo debe actualizarse
Reemplaza el Provider existente por el siguiente código. Luego, sustituye el identificador de tu grupo de apps por <YOUR APP GROUP>:

ios/NewsWidgets/NewsWidgets.swift

struct Provider: TimelineProvider {

// Placeholder is used as a placeholder when the widget is first displayed
    func placeholder(in context: Context) -> NewsArticleEntry {
//      Add some placeholder title and description, and get the current date
      NewsArticleEntry(date: Date(), title: "Placeholder Title", description: "Placeholder description")
    }

// Snapshot entry represents the current time and state
    func getSnapshot(in context: Context, completion: @escaping (NewsArticleEntry) -> ()) {
      let entry: NewsArticleEntry
      if context.isPreview{
        entry = placeholder(in: context)
      }
      else{
        //      Get the data from the user defaults to display
        let userDefaults = UserDefaults(suiteName: <YOUR APP GROUP>)
        let title = userDefaults?.string(forKey: "headline_title") ?? "No Title Set"
        let description = userDefaults?.string(forKey: "headline_description") ?? "No Description Set"
        entry = NewsArticleEntry(date: Date(), title: title, description: description)
      }
        completion(entry)
    }

//    getTimeline is called for the current and optionally future times to update the widget
    func getTimeline(in context: Context, completion: @escaping (Timeline<Entry>) -> ()) {
//      This just uses the snapshot function you defined earlier
      getSnapshot(in: context) { (entry) in
// atEnd policy tells widgetkit to request a new entry after the date has passed
        let timeline = Timeline(entries: [entry], policy: .atEnd)
                  completion(timeline)
              }
    }
}
El Provider del código anterior se ajusta a un TimelineProvider. Provider tiene tres métodos diferentes:

El método placeholder genera una entrada de marcador de posición cuando el usuario obtiene una vista previa del widget de la pantalla principal por primera vez.
45a0f64240c12efe.png

El método getSnapshot lee los datos de los valores predeterminados del usuario y genera la entrada para la hora actual.
El método getTimeline muestra entradas de cronograma. Esto es útil cuando tienes momentos predecibles para actualizar tu contenido. En este codelab, se usa la función getSnapshot para obtener el estado actual. El método .atEnd le indica al widget de la pantalla principal que actualice los datos una vez transcurrido el tiempo actual.
Comenta en NewsWidgets_Previews
El uso de vistas previas está fuera del alcance de este codelab. Consulta la documentación de Apple sobre widgets de depuración para conocer más detalles sobre la vista previa de los widgets de la pantalla principal de SwiftUI.

Guarda todos los archivos y vuelve a ejecutar el destino de la app y el widget.
Vuelve a ejecutar los objetivos para validar que la app y el widget de la pantalla principal funcionen.

Selecciona el esquema de la app en Xcode para ejecutar el destino de la app.
Selecciona el esquema de extensión en Xcode para ejecutar el destino de la extensión.
Navega a la página de un artículo en la app.
Haz clic en el botón para actualizar el título. El widget de la pantalla principal también debe actualizar el título.
Cómo actualizar el código de Android
Agrega el XML del widget de la pantalla principal.
En Android Studio, actualiza los archivos generados en el paso anterior.Abre el archivo res/layout/news_widget.xml. Define la estructura y el diseño del widget de la pantalla principal. Selecciona Code en la esquina superior derecha y reemplaza el contenido de ese archivo con el siguiente código:

android/app/res/layout/news_widget.xml

<RelativeLayout xmlns:android="http://schemas.android.com/apk/res/android"
   xmlns:app="http://schemas.android.com/apk/res-auto"
   xmlns:tools="http://schemas.android.com/tools"
   android:id="@+id/widget_container"
   style="@style/Widget.Android.AppWidget.Container"
   android:layout_width="wrap_content"
   android:layout_height="match_parent"
   android:background="@android:color/white"
   android:theme="@style/Theme.Android.AppWidgetContainer">
   
   <TextView
       android:id="@+id/headline_title"
       style="@style/Widget.Android.AppWidget.InnerView"
       android:layout_width="wrap_content"
       android:layout_height="wrap_content"
       android:layout_alignParentStart="true"
       android:layout_alignParentLeft="true"
       android:layout_marginStart="8dp"
       android:layout_marginLeft="8dp"
       android:background="@android:color/white"
       android:text="Title"
       android:textSize="20sp"
       android:textStyle="bold" />

   <TextView
       android:id="@+id/headline_description"
       style="@style/Widget.Android.AppWidget.InnerView"
       android:layout_width="wrap_content"
       android:layout_height="wrap_content"
       android:layout_below="@+id/headline_title"
       android:layout_alignParentStart="true"
       android:layout_alignParentLeft="true"
       android:layout_marginStart="8dp"
       android:layout_marginLeft="8dp"
       android:layout_marginTop="4dp"
       android:background="@android:color/white"
       android:text="Title"
       android:textSize="16sp" />

</RelativeLayout>
Este XML define dos vistas de texto: una para el título del artículo y la otra para la descripción. Estas vistas de texto también definen el estilo. Regresarás a este archivo a lo largo de este codelab.

Nota: Este archivo en formato XML pertenece a la base de código estándar de Android. Define la IU del widget de la pantalla principal, pero describir su función en detalle supera el alcance de este codelab. Para obtener más información sobre el desarrollo de Android, consulta la documentación de la Guía para desarrolladores de Android.

Cómo actualizar la funcionalidad del NewsWidget
Abre el archivo de código fuente de Kotlin NewsWidget.kt. Este archivo contiene una clase generada llamada NewsWidget que extiende la clase AppWidgetProvider.

La clase NewsWidget contiene tres métodos de su superclase. Modificarás el método onUpdate. Android llama a este método para los widgets a intervalos fijos.

Nota: Android solicita que los widgets se "actualicen automáticamente". llamando a onUpdate en intervalos fijos. El intervalo predeterminado es de 86,400,000 milisegundos o 24 horas. También puedes hacerlo de manera programática. El paquete home_widget le indica a Android que llame a onUpdate cuando llamas a updateWidget en el código Dart.

Reemplaza el contenido del archivo NewsWidget.kt con el siguiente código:

android/app/java/com.mydomain.homescreen_widgets/NewsWidget.kt

// Import will depend on App ID.
package com.mydomain.homescreen_widgets

import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.Context
import android.widget.RemoteViews

// New import.
import es.antonborri.home_widget.HomeWidgetPlugin


/**
 * Implementation of App Widget functionality.
 */
class NewsWidget : AppWidgetProvider() {
    override fun onUpdate(
            context: Context,
            appWidgetManager: AppWidgetManager,
            appWidgetIds: IntArray,
    ) {
        for (appWidgetId in appWidgetIds) {
            // Get reference to SharedPreferences
            val widgetData = HomeWidgetPlugin.getData(context)
            val views = RemoteViews(context.packageName, R.layout.news_widget).apply {

                val title = widgetData.getString("headline_title", null)
                setTextViewText(R.id.headline_title, title ?: "No title set")

                val description = widgetData.getString("headline_description", null)
                setTextViewText(R.id.headline_description, description ?: "No description set")
            }

            appWidgetManager.updateAppWidget(appWidgetId, views)
        }
    }
}
Ahora, cuando se llame a onUpdate, Android obtendrá los valores más recientes del almacenamiento local usando el método the widgetData.getString() y, luego, llamará a setTextViewText para cambiar el texto que se muestra en el widget de la pantalla principal.

Prueba las actualizaciones
Prueba la app para asegurarte de que los widgets de la pantalla principal se actualicen con datos nuevos. Para actualizar los datos, usa la opción Actualizar pantalla principal FloatingActionButton en las páginas de los artículos. El widget de la pantalla principal debería actualizarse con el título del artículo.

