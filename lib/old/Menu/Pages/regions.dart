// import 'package:flutter/material.dart';
// import '../../Json/region_json.dart';
// import '/Components/button.dart';
// import '/Components/colors.dart';
// import '/Components/input_field.dart';
// import '/SQLite/database_helper.dart';
//
// class Regions extends StatefulWidget {
//   const Regions({super.key});
//
//   @override
//   State<Regions> createState() => _RegionsState();
// }
//
// class _RegionsState extends State<Regions> {
//   late DatabaseHelper handler;
//   late Future<List<RegionsJson>> regions;
//   final db = DatabaseHelper();
//
//   @override
//   void initState() {
//     super.initState(); // ✅ d’abord
//     handler = db;      // ton instance de DBHelper
//     regions = handler.getRegions(); // charge les régions
//   }
//
//
//   Future<List<RegionsJson>> getAllRegion()async{
//     return await handler.getRegions();
//   }
//
//   Future<void> _onRefresh()async{
//       setState(() {
//         regions = getAllRegion();
//       });
//   }
//
//   Future<List<RegionsJson>> filter ()async{
//     return await handler.filter(searchController.text);
//   }
//
//   final regNameFr = TextEditingController();
//   final regNameAr = TextEditingController();
//   final regCom = TextEditingController();
//   final regWikipedia_url = TextEditingController();
//   final searchController = TextEditingController();
//   bool isSearchOn = false;
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       floatingActionButton: FloatingActionButton(
//         onPressed: (){
//           addDialog();
//           regNameFr.clear();
//           regNameAr.clear();
//           regCom.clear();
//           regWikipedia_url.clear();
//
//         },
//         child: const Icon(Icons.add),
//       ),
//       appBar: AppBar(
//         toolbarHeight: 70,
//         title: isSearchOn?  Container(
//           margin: const EdgeInsets.symmetric(horizontal: 2,vertical: 10),
//           padding: const EdgeInsets.symmetric(horizontal: 10,vertical: 10),
//           width: MediaQuery.of(context).size.width *.4,
//           height: 45,
//           decoration: BoxDecoration(
//             borderRadius: BorderRadius.circular(8),
//             color: Colors.white,
//             boxShadow: [
//               BoxShadow(
//                 color: Colors.grey.withOpacity(.5),
//                 blurRadius: 1,
//                 spreadRadius: 0
//               )
//             ]
//           ),
//           child: TextFormField(
//             onChanged: (value){
//               setState(() {
//                 regions = filter();
//               });
//             },
//             controller: searchController,
//             decoration: InputDecoration(
//               suffixIcon: searchController.text.isNotEmpty? IconButton(
//                   onPressed: (){
//                     setState(() {
//                       searchController.clear();
//                       _onRefresh();
//                     });
//                   },
//                   icon: const Icon(Icons.clear,size: 17)):const SizedBox(),
//               border: InputBorder.none,
//               hintText: "Search regions here",
//               icon: const Icon(Icons.search),
//             ),
//           ),
//         ) : const Text("regions"),
//         actions: [
//           Padding(
//             padding: const EdgeInsets.symmetric(horizontal: 10.0),
//             child: IconButton(onPressed: (){
//               setState(() {
//                 isSearchOn = !isSearchOn;
//               });
//             }, icon: const Icon(Icons.search)),
//           )
//         ],
//       ),
//       body: FutureBuilder(
//         future: regions,
//         builder: (BuildContext context, AsyncSnapshot<List<RegionsJson>> snapshot) {
//           if(snapshot.connectionState == ConnectionState.waiting){
//             return const Center(
//                 child: CircularProgressIndicator());
//           }else if(snapshot.hasData && snapshot.data!.isEmpty){
//             return const Center(child: Text("No account found"));
//           }else if(snapshot.hasError){
//             return Text(snapshot.error.toString());
//           }else{
//             final items = snapshot.data?? <RegionsJson>[];
//             return ListView.builder(
//                 itemCount: items.length,
//                 itemBuilder: (context,index){
//               return ListTile(
//                 leading: CircleAvatar(
//                   radius: 20,
//                   child: Text(items[index].nomAr[0]),
//                 ),
//                 title: Text(items[index].nomAr),
//                 subtitle: Text(items[index].nomAr),
//                 trailing: IconButton(
//                   onPressed: (){
//                     setState(() {
//                       deleteRegion(items[index].id);
//                     });
//                   },
//                   icon: Icon(Icons.delete,color: Colors.red.shade900),
//                 ),
//
//                 onTap: (){
//                   setState(() {
//                     //To open update dialog
//                     updateDialog(items[index].id);
//
//                     //To show selected account in textfield for update method
//                     regNameFr.text = items[index].nomFr;
//                     regNameAr.text = items[index].nomAr;
//                   });
//                 },
//                 tileColor: index%2 == 1? primaryColor.withOpacity(.03) : Colors.transparent,
//               );
//             });
//           }
//         },
//
//       )
//     );
//   }
//
//   void addDialog(){
//     showDialog(context: context, builder: (context){
//       return  AlertDialog(
//         title: const Text("Add New Region"),
//         content: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//            InputField(hint: "Region en Fr", icon: Icons.person, controller: regNameFr),
//            InputField(hint: "Region en Ar", icon: Icons.account_circle_rounded, controller: regNameAr),
//           ],
//         ),
//
//         actions: [
//           Button(
//               label: "ADD REGION",
//               press: (){
//                 Navigator.pop(context);
//                 addRegion();
//           })
//         ],
//       );
//     });
//   }
//
//   //Update Dialog
//   void updateDialog(id){
//     showDialog(context: context, builder: (context){
//       return  AlertDialog(
//         title: const Text("Update Region"),
//         content: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             InputField(hint: "Region En Fr", icon: Icons.person, controller: regNameFr),
//             InputField(hint: "Region en Ar", icon: Icons.account_circle_rounded, controller: regNameAr),
//           ],
//         ),
//
//         actions: [
//           Button(
//               label: "UPDATE",
//               press: (){
//                 Navigator.pop(context);
//                 //Lets create update method
//                 updateRegion(id);
//               })
//         ],
//       );
//     });
//   }
//
//
//   //Add Account
//   void addRegion()async{
//     var res = await handler.insertRegion(
//         RegionsJson(
//           nomFr : regNameFr.text,
//           nomAr: regNameAr.text,
//           //image: '',
//           //com:
//           //regionwiki
//         )
//     );
//
//       if(res>0){
//       setState(() {
//         _onRefresh();
//       });
//      }
//   }
//
//   //Delete Account
//   void deleteRegion(id)async{
//     var res = await handler.deleteRegion(id);
//     if(res > 0){
//       setState(() {
//         _onRefresh();
//       });
//     }
//   }
//
//   //Update Account
//  void updateRegion(id)async{
//    var res = await handler.updateRegion(regNameFr.text, regNameAr.text, id);
//    if(res>0){
//      setState(() {
//        _onRefresh();
//      });
//    }
//  }
//
// }
