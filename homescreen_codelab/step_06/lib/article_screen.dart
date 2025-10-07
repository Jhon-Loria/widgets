import 'package:flutter/material.dart';
// Nuevo: importa el paquete home_widget.
import 'package:home_widget/home_widget.dart';

import 'home_screen.dart';
import 'news_data.dart';

// ... (El resto del código de la clase ArticleScreen va aquí, sin cambios)

class _ArticleScreenState extends State<ArticleScreen> {
  // Nuevo: añade esta GlobalKey (para obtener el contexto y tamaño del widget)
  final _globalKey = GlobalKey();
  String? imagePath; // Almacenará la ruta temporalmente

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.article.title!),
      ),
      // Nuevo: añade este FloatingActionButton para renderizar la imagen
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          if (_globalKey.currentContext != null) {
            // Renderiza el widget LineChart como una imagen PNG
            var path = await HomeWidget.renderFlutterWidget(
              const LineChart(),
              fileName: 'screenshot', // Nombre del archivo PNG
              key: 'filename', // Clave usada para guardar la ruta del archivo en SharedPreferences
              logicalSize: _globalKey.currentContext!.size,
              pixelRatio:
                  MediaQuery.of(_globalKey.currentContext!).devicePixelRatio,
            );
            setState(() {
              imagePath = path as String?;
            });
          }
          // También actualiza el texto del widget (Paso 4)
          updateHeadline(widget.article); 
        },
        label: const Text('Update Homescreen'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          Text(
            widget.article.description!,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 20.0),
          Text(widget.article.articleText!),
          const SizedBox(height: 20.0),
          Center(
            // Nuevo: Asigna la GlobalKey al LineChart que quieres renderizar
            key: _globalKey, 
            child: const LineChart(),
          ),
          const SizedBox(height: 20.0),
          Text(widget.article.articleText!),
        ],
      ),
    );
  }
}