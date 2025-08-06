import 'dart:convert';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_html/flutter_html.dart';

import '../../main.dart';
import '../../pages/all_hadith_page.dart';
import '../Contact_Page/contact_page.dart';
import '../add_page.dart';

//Home Screen
class HomeActivity extends StatefulWidget {
  const HomeActivity({super.key});

  @override
  _HomeActivityState createState() => _HomeActivityState();
}
class _HomeActivityState extends State<HomeActivity> {
  bool isLoading = true;
  bool hasError = false;
  late TodaysHadith todaysHadith;

  void showSnackBar(String message, BuildContext context) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  void initState() {
    super.initState();
    fetchTodaysHadith();
  }

  // Fetch Today's Hadith with error handling
  Future<void> fetchTodaysHadith() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    Uri url = Uri.parse(base);
    var connectivityResult = await Connectivity().checkConnectivity();
    bool hasInternet = connectivityResult != ConnectivityResult.none;

    try {
      setState(() {
        isLoading = true;
        hasError = false;
      });

      // 🔹 ক্যাশ থেকে আগের ডাটা পড়ুন
      String? cachedData = prefs.getString("hadith_data");

      if (cachedData != null) {
        setState(() {
          todaysHadith = todaysHadithFromJson(cachedData);
          isLoading = false;
        });
      }

      // 🔹 ইন্টারনেট থাকলে API থেকে নতুন ডাটা আনুন
      if (hasInternet) {
        final response = await http.get(url);

        if (response.statusCode == 200) {
          final String apiData = response.body;

          // 🔹 ক্যাশড ডাটা এবং API ডাটা তুলনা করুন
          if (cachedData == null || cachedData != apiData) {
            // যদি নতুন ডাটা আলাদা হয়, তাহলে ক্যাশ আপডেট করুন
            await prefs.setString("hadith_data", apiData);
            setState(() {
              todaysHadith = todaysHadithFromJson(apiData);
            });
          }
        } else {
          setState(() {
            hasError = true;
          });
          showSnackBar("Failed to load Hadith: ${response.statusCode}", context);
        }
      } else if (!hasInternet && cachedData == null) {
        setState(() {
          hasError = true;
        });
        showSnackBar("No internet connection and no cached data available.", context);
      }
    } catch (e) {
      setState(() {
        hasError = true;
      });
      showSnackBar("Error fetching API: $e", context);
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }



  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF101720),
      appBar: AppBar(
        title: const Text(
          "ডেইলি তালিম",
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
        ),
        centerTitle: true,
        backgroundColor: const Color(0xFF16dd56),
        actions: [
          // IconButton(
          //   onPressed: () => showSnackBar("I am Search", context),
          //   icon: const Icon(Icons.search, color: Colors.black),
          // ),
        ],
      ),
      drawer: Drawer(
        child: ListView(
          children: [
            DrawerHeader(
              decoration: const BoxDecoration(color: Colors.green),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  Icon(Icons.menu_book, color: Colors.white, size: 40),
                  SizedBox(height: 10),
                  Text(
                    'ডেইলি তালিম',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            const ListTile(
              title: Text("সহিহ বুখারি", style: TextStyle(color: Colors.black)),
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.settings, color: Colors.black),
              title: const Text("Setting", style: TextStyle(color: Colors.black)),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const Setting()),
                );
              },
            ),
          ],
        ),
      ),
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(height: 2, width: double.infinity, color: Colors.white54),
          BottomNavigationBar(
            backgroundColor: const Color(0xFF101720),
            type: BottomNavigationBarType.fixed,
            selectedFontSize: 0,
            unselectedFontSize: 0,
            currentIndex: 0,
            selectedItemColor: Colors.white, // নির্বাচিত আইটেমের রঙ সাদা হবে
            unselectedItemColor: const Color(0xFF16db65), // অ-নির্বাচিত আইটেমের রঙ সবুজ
            onTap: (index) {
              if (index == 1) {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const AllHadithPage()),
                );
              } else if (index == 2) {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const ContactPage()),
                );
              } else if (index == 3) {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => AddPage()),
                );
              }
            },
            items: [
              BottomNavigationBarItem(
                icon: Icon(Icons.home_filled, color: const Color(0xFF16db65), size: 30),
                label: "",
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.book, color: const Color(0xFF16db65), size: 30),
                label: "",
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.perm_contact_cal, color: const Color(0xFF16db65), size: 30),
                label: "",
              ),
              BottomNavigationBarItem(
                icon: SvgPicture.asset(
                  'assets/makkha.svg',
                  color: const Color(0xFF16db65),
                  width: 35,
                  height: 36,
                ),
                label: "",
              ),
            ],
          ),
        ],
      ),

      body: RefreshIndicator(
        onRefresh: fetchTodaysHadith, // ড্র্যাগ করলে API রিফ্রেশ হবে
        child: isLoading
            ? const Center(child: CircularProgressIndicator())
            : hasError
            ? Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                "ইন্টারনেট সংযোগ নেই, এবং সংরক্ষিত ডেটাও নেই।",
                style: TextStyle(color: Colors.white),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: fetchTodaysHadith, // Retry the fetch
                child: const Text("Retry"),
              ),
            ],
          ),
        )
            : SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: const [
                  Icon(Icons.star, color: Colors.greenAccent, size: 20),
                  SizedBox(width: 8),
                  Text(
                    "আজকের তালিম",
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.greenAccent,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Html(
                data: "<p style='text-align:center; font-size: 18px; font-weight: bold; font-family: Amiri; color: white;'>${todaysHadith.todaysHadith.ar}</p>",
                style: {
                  "p": Style(
                    fontSize: FontSize(20),
                    fontWeight: FontWeight.bold,
                    fontFamily: "Amiri",
                    color: Colors.white,
                    textAlign: TextAlign.center,
                  ),
                },
              ),
              const SizedBox(height: 12),
              Html(
                data: "<p style='font-size: 16px; color: white;'>${todaysHadith.todaysHadith.bn}</p>",
                style: {
                  "p": Style(
                    fontSize: FontSize(16),
                    color: Colors.white,
                  ),
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}








// class HomeActivity extends StatefulWidget {
//   const HomeActivity({super.key});
//
//   @override
//   _HomeActivityState createState() => _HomeActivityState();
// }
//
// class _HomeActivityState extends State<HomeActivity> {
//   bool isLoading = true;
//   bool hasError = false;
//   late TodaysHadith todaysHadith;
//
//   void showSnackBar(String message, BuildContext context) {
//     ScaffoldMessenger.of(context)
//         .showSnackBar(SnackBar(content: Text(message)));
//   }
//
//   @override
//   void initState() {
//     super.initState();
//     fetchTodaysHadith();
//   }
//
//   // Fetch Today's Hadith with error handling
//   Future<void> fetchTodaysHadith() async {
//     SharedPreferences prefs = await SharedPreferences.getInstance();
//     Uri url = Uri.parse(base);
//     var connectivityResult = await Connectivity().checkConnectivity();
//     bool hasInternet = connectivityResult != ConnectivityResult.none;
//
//     bool isFirstLoad = prefs.getBool("first_load_done") ?? false;
//
//     try {
//       setState(() {
//         isLoading = true;
//       });
//
//       String? cachedData = prefs.getString("hadith_data");
//
//       if (cachedData != null) {
//         setState(() {
//           todaysHadith = todaysHadithFromJson(cachedData);
//           isLoading = false;
//         });
//       }
//
//       if (hasInternet && !isFirstLoad) {
//         final response = await http.get(url);
//
//         if (response.statusCode == 200) {
//           final data = response.body;
//           await prefs.setString("hadith_data", data);
//           await prefs.setBool("first_load_done", true);
//           setState(() {
//             todaysHadith = todaysHadithFromJson(data);
//             isLoading = false;
//           });
//         } else {
//           setState(() {
//             isLoading = false;
//             hasError = true;
//           });
//           showSnackBar("Failed to load Hadith: ${response.statusCode}", context);
//         }
//       } else if (!hasInternet) {
//         setState(() {
//           isLoading = false;
//           hasError = true;
//         });
//         showSnackBar("No internet connection, showing cached data.", context);
//       }
//     } catch (e) {
//       setState(() {
//         isLoading = false;
//         hasError = true;
//       });
//       showSnackBar("Error fetching API: $e", context);
//     }
//   }
//
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: const Color(0xFF101720),
//       appBar: AppBar(
//         title: const Text(
//           "ডেইলি তালিম",
//           style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
//         ),
//         centerTitle: true,
//         backgroundColor: const Color(0xFF16dd56),
//         actions: [
//           IconButton(
//             onPressed: () => showSnackBar("I am Search", context),
//             icon: const Icon(Icons.search, color: Colors.black),
//           ),
//           // IconButton(
//           //   onPressed: () {
//           //     Navigator.push(
//           //       context,
//           //       MaterialPageRoute(builder: (context) => const SettingsPage()),
//           //     );
//           //   },
//           //   icon: const Icon(Icons.settings, color: Colors.black),
//           // ),
//         ],
//       ),
//
//       //Drawer Navigation
//       drawer: Drawer(
//         child: ListView(
//           children: [
//             DrawerHeader(
//               decoration: const BoxDecoration(color: Colors.green),
//               child: Column(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: const [
//                   Icon(Icons.menu_book, color: Colors.white, size: 40),
//                   SizedBox(height: 10),
//                   Text(
//                     'ডেইলি তালিম',
//                     style: TextStyle(
//                       color: Colors.white,
//                       fontSize: 20,
//                       fontWeight: FontWeight.bold,
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//             // const ListTile(
//             //   leading: Icon(Icons.book, color: Colors.black),
//             //   title: Text("সহিহ বুখারি", style: TextStyle(color: Colors.black)),
//             //   subtitle: Text("মোট হাদিস ৭৫৪৪"),
//             // ),
//             // const Divider(),
//             const ListTile(
//               // leading: Icon(Icons.book, color: Colors.black),
//               title: Text("সহিহ বুখারি", style: TextStyle(color: Colors.black)),
//               // subtitle: Text("মোট হাদিস ৭৫৪৪"),
//             ),
//             const Divider(),
//
//             ListTile(
//               leading: const Icon(Icons.info_outline, color: Colors.black),
//               title: const Text("About", style: TextStyle(color: Colors.black)),
//               onTap: () {
//                 Navigator.push(
//                   context,
//                   MaterialPageRoute(builder: (context) => const AboutPage()),
//                 );
//
//               },
//             ),
//             ListTile(
//               leading: const Icon(Icons.info_outline, color: Colors.black),
//               title: const Text("About", style: TextStyle(color: Colors.black)),
//               onTap: () {
//                 Navigator.push(
//                   context,
//                   MaterialPageRoute(builder: (context) => const AboutPage()),
//                 );
//
//               },
//             ),
//             ListTile(
//               leading: const Icon(Icons.info_outline, color: Colors.black),
//               title: const Text("About", style: TextStyle(color: Colors.black)),
//               onTap: () {
//                 Navigator.push(
//                   context,
//                   MaterialPageRoute(builder: (context) => const AboutPage()),
//                 );
//
//               },
//             ),
//             ListTile(
//               leading: const Icon(Icons.info_outline, color: Colors.black),
//               title: const Text("About", style: TextStyle(color: Colors.black)),
//               onTap: () {
//                 Navigator.push(
//                   context,
//                   MaterialPageRoute(builder: (context) => const AboutPage()),
//                 );
//
//               },
//             ),
//             ListTile(
//               leading: const Icon(Icons.info_outline, color: Colors.black),
//               title: const Text("About", style: TextStyle(color: Colors.black)),
//               onTap: () {
//                 Navigator.push(
//                   context,
//                   MaterialPageRoute(builder: (context) => const AboutPage()),
//                 );
//               },
//               //   ListTile(
//               //     l
//               //   const Divider(height: 10.0, thickness: 2.0), // ✅ Divider
//               // )
//               //   ListTile(
//               //     leading: const Icon(Icons.book),
//               //     title: const Text("সহিহ বুখারি"),
//               //   ),
//               //   const Divider(height: 10.0, thickness: 2.0), // ✅ Divider
//
//             ),
//             ListTile(
//               leading: const Icon(Icons.info_outline, color: Colors.black),
//               title: const Text("About", style: TextStyle(color: Colors.black)),
//               onTap: () {
//                 Navigator.push(
//                   context,
//                   MaterialPageRoute(builder: (context) => const AboutPage()),
//                 );
//
//               },
//             ),
//             ListTile(
//               leading: const Icon(Icons.info_outline, color: Colors.black),
//               title: const Text("About", style: TextStyle(color: Colors.black)),
//               onTap: () {
//                 Navigator.push(
//                   context,
//                   MaterialPageRoute(builder: (context) => const AboutPage()),
//                 );
//
//               },
//             ),
//             ListTile(
//               leading: const Icon(Icons.info_outline, color: Colors.black),
//               title: const Text("About", style: TextStyle(color: Colors.black)),
//               onTap: () {
//                 Navigator.push(
//                   context,
//                   MaterialPageRoute(builder: (context) => const AboutPage()),
//                 );
//
//               },
//             ),
//             ListTile(
//               leading: const Icon(Icons.info_outline, color: Colors.black),
//               title: const Text("About", style: TextStyle(color: Colors.black)),
//               onTap: () {
//                 Navigator.push(
//                   context,
//                   MaterialPageRoute(builder: (context) => const AboutPage()),
//                 );
//
//               },
//             ),
//             ListTile(
//               leading: const Icon(Icons.info_outline, color: Colors.black),
//               title: const Text("About", style: TextStyle(color: Colors.black)),
//               onTap: () {
//                 Navigator.push(
//                   context,
//                   MaterialPageRoute(builder: (context) => const AboutPage()),
//                 );
//
//               },
//             ),
//             ListTile(
//               leading: const Icon(Icons.info_outline, color: Colors.black),
//               title: const Text("About", style: TextStyle(color: Colors.black)),
//               onTap: () {
//                 Navigator.push(
//                   context,
//                   MaterialPageRoute(builder: (context) => const AboutPage()),
//                 );
//
//               },
//             ),
//             ListTile(
//               leading: const Icon(Icons.info_outline, color: Colors.black),
//               title: const Text("About", style: TextStyle(color: Colors.black)),
//               onTap: () {
//                 Navigator.push(
//                   context,
//                   MaterialPageRoute(builder: (context) => const AboutPage()),
//                 );
//
//               },
//             ),
//             ListTile(
//               leading: const Icon(Icons.info_outline, color: Colors.black),
//               title: const Text("About", style: TextStyle(color: Colors.black)),
//               onTap: () {
//                 Navigator.push(
//                   context,
//                   MaterialPageRoute(builder: (context) => const AboutPage()),
//                 );
//
//               },
//             ),
//             ListTile(
//               leading: const Icon(Icons.info_outline, color: Colors.black),
//               title: const Text("About", style: TextStyle(color: Colors.black)),
//               onTap: () {
//                 Navigator.push(
//                   context,
//                   MaterialPageRoute(builder: (context) => const AboutPage()),
//                 );
//
//               },
//             ),
//             ListTile(
//               leading: const Icon(Icons.info_outline, color: Colors.black),
//               title: const Text("About", style: TextStyle(color: Colors.black)),
//               onTap: () {
//                 Navigator.push(
//                   context,
//                   MaterialPageRoute(builder: (context) => const AboutPage()),
//                 );
//
//               },
//             ),
//           ],
//         ),
//       ),
//       bottomNavigationBar: Column(
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           Container(height: 2, width: double.infinity, color: Colors.white54),
//           BottomNavigationBar(
//             backgroundColor: const Color(0xFF101720),
//             type: BottomNavigationBarType.fixed,
//             selectedFontSize: 0,
//             unselectedFontSize: 0,
//             currentIndex: 0,
//             onTap: (index) {
//               if (index == 1) {
//                 Navigator.push(
//                   context,
//                   MaterialPageRoute(builder: (context) => const AllHadithPage()),
//
//                 );
//               }else if (index == 2) {
//                 Navigator.push(
//                   context,
//                   MaterialPageRoute(builder: (context) => const ContactPage()),
//
//                 );
//               } else if (index == 3) {
//                 Navigator.push(
//                   context,
//                   MaterialPageRoute(builder: (context) => AddPage()), // Without the const keyword
//                 );
//               }
//             },
//
//
//             items: [
//               BottomNavigationBarItem(
//                 icon: Icon(Icons.home_filled,
//                     color: const Color(0xFF16db65), size: 30),
//                 label: "",
//               ),
//               BottomNavigationBarItem(
//                 icon: Icon(Icons.book,
//                     color: const Color(0xFF16db65),  size: 30),
//                 label: "",
//               ),
//               BottomNavigationBarItem(
//                 icon: Icon(Icons.perm_contact_cal,
//                     color: const Color(0xFF16db65), size: 30),
//                 label: "",
//               ),
//               BottomNavigationBarItem(
//                 icon: SvgPicture.asset(
//                   'assets/makkha.svg',
//                   color: const Color(0xFF16db65),
//                   width: 35,
//                   height: 36,
//                 ),
//                 label: "",
//               ),
//             ],
//           ),
//         ],
//       ),
//       body: isLoading
//           ? const Center(child: CircularProgressIndicator())
//           : hasError
//           ? Center(
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             const Text(
//               "ইন্টারনেট সংযোগ নেই, এবং সংরক্ষিত ডেটাও নেই।",
//               style: TextStyle(color: Colors.white),
//             ),
//             const SizedBox(height: 20),
//             ElevatedButton(
//               onPressed: fetchTodaysHadith, // Retry the fetch
//               child: const Text("Retry"),
//             ),
//           ],
//         ),
//       )
//           : SingleChildScrollView(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             // TimePickerDialog(initialTime: InitialTime),
//             Row(
//               children: const [
//                 Icon(Icons.star, color: Colors.greenAccent, size: 20),
//                 SizedBox(width: 8),
//                 Text(
//                   "আজকের তালিম",
//                   style: TextStyle(
//                     fontSize: 20,
//                     fontWeight: FontWeight.bold,
//                     color: Colors.greenAccent,
//                   ),
//                 ),
//               ],
//             ),
//
//             const SizedBox(height: 18),
//             Html(
//               data: "<p style='text-align:center; font-size: 18px; font-weight: bold; font-family: Amiri; color: white;'>${todaysHadith.todaysHadith.ar}</p>",
//               style: {
//                 "p": Style(
//                   fontSize: FontSize(20),
//                   fontWeight: FontWeight.bold,
//                   fontFamily: "Amiri",
//                   color: Colors.white,
//                   textAlign: TextAlign.center,
//                 ),
//               },
//             ),
//             const SizedBox(height: 12),
//             Html(
//               data: "<p style='font-size: 16px; color: white;'>${todaysHadith.todaysHadith.bn}</p>",
//               style: {
//                 "p": Style(
//                   fontSize: FontSize(16),
//                   color: Colors.white,
//                 ),
//               },
//             ),
//             //Optional: English Translation
//             // const SizedBox(height: 12),
//             // Html(
//             //   data: "<p style='font-size: 18px; color: white;'>${todaysHadith.todaysHadith.en}</p>",
//             //   style: {
//             //     "p": Style(
//             //       fontSize: FontSize(18.0),
//             //       color: Colors.white,
//             //     ),
//             //   },
//             // ),
//
//
//
//           ],
//         ),
//       ),
//     );
//   }
// }


// // API Base URL
// const String base = "https://dailytalim.cpik.ac.bd/";
//
// // JSON Parsing
// TodaysHadith todaysHadithFromJson(String str) {
//   final jsonData = json.decode(str);
//   return TodaysHadith.fromJson(jsonData);
// }
//
// // Model Classes
// class TodaysHadith {
//   final TodaysHadithClass todaysHadith;
//
//   TodaysHadith({required this.todaysHadith});
//
//   factory TodaysHadith.fromJson(Map<String, dynamic> json) {
//     return TodaysHadith(
//       todaysHadith: TodaysHadithClass.fromJson(json["todaysHadith"]),
//     );
//   }
// }
//
//
// class TodaysHadithClass {
//   final String ar;
//   final String bn;
//   final String? en;
//
//   TodaysHadithClass({
//     required this.ar,
//     required this.bn,
//     this.en,
//   });
//
//   factory TodaysHadithClass.fromJson(Map<String, dynamic> json) {
//     return TodaysHadithClass(
//       ar: json["ar"] ?? "",
//       bn: json["bn"] ?? "",
//       en: json["en"],
//     );
//   }
// }
