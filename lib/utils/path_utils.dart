// import 'dart:io';

// /// Adapte un chemin récupéré de la base de données pour Linux ou Windows
// String adaptPathForOS(String dbPath) {
//   if (Platform.isLinux) {
//     // Remplace le préfixe Windows par le préfixe Linux
//     return dbPath.replaceAll(
//       r'\mnt\65833C942462E4CD\\', // si ton DB stocke les chemins Windows style /mnt/...
//       '/media/barribar/NewDisc/'
//     ).replaceAll('\\', '/'); // Converti les backslashes éventuels
//   }
//   // Sur Windows ou Mac, on renvoie le chemin tel quel
//   return dbPath;
// }


// Utilisation dans ton code

// Quand tu récupères un chemin depuis la base :

// import 'utils/path_utils.dart';

// final dbPath = adaptPathForOS(recordFromDb.path);
// final dir = Directory(dbPath);

// if (dir.existsSync()) {
//   final files = dir.listSync();
//   // traiter les fichiers
// } else {
//   print("Le dossier n'existe pas : $dbPath");
// }