// Import will depend on App ID.
package com.mydomain.homescreen_widgets // ¡Asegúrate de que este 'package' coincida con el tuyo!

import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.Context
import android.graphics.Bitmap // Nuevo
import android.graphics.BitmapFactory // Nuevo
import android.widget.RemoteViews
import java.io.File // Nuevo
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
            val widgetData = HomeWidgetPlugin.getData(context)
            val views = RemoteViews(context.packageName, R.layout.news_widget).apply {

                // Lógica de texto (del Paso 4)
                val title = widgetData.getString("headline_title", null)
                setTextViewText(R.id.headline_title, title ?: "No title set")

                val description = widgetData.getString("headline_description", null)
                setTextViewText(R.id.headline_description, description ?: "No description set")

                // Nuevo: Lógica para obtener la imagen del gráfico (PNG)
                // Obtener la ruta del archivo guardada por Flutter
                val imageName = widgetData.getString("filename", null) 
                val imageFile = File(imageName)
                val imageExists = imageFile.exists()
                
                if (imageExists) {
                    // Decodificar el archivo PNG a un Bitmap
                    val myBitmap: Bitmap = BitmapFactory.decodeFile(imageFile.absolutePath)
                    // Asignar el Bitmap al ImageView del widget
                    setImageViewBitmap(R.id.widget_image, myBitmap) 
                } else {
                    // Solo para depuración
                    println("image not found!, looked @: ${imageName}")
                }
            }

            appWidgetManager.updateAppWidget(appWidgetId, views)
        }
    }
}