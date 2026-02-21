import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_fconline/function.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'secondScreen.dart';
import 'rank_webview.dart';
import 'package:http/http.dart' as http; //http 패키지 임포트

import 'package:flutter_dotenv/flutter_dotenv.dart';



Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: ".env");
  initApiEnv();
  await MobileAds.instance.initialize();
  AdManager.init();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: '정보 입력창',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1A2E4F),
          brightness: Brightness.light,
        ).copyWith(
          surface: const Color(0xFFF7F8FA),
          background: const Color(0xFFF7F8FA),
        ),
        scaffoldBackgroundColor: const Color(0xFFF7F8FA),
        textTheme: GoogleFonts.ibmPlexSansTextTheme(),
        appBarTheme: AppBarTheme(
          elevation: 0,
          centerTitle: false,
          backgroundColor: Colors.transparent,
          foregroundColor: const Color(0xFF0E1B2E),
          titleTextStyle: GoogleFonts.ibmPlexSans(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF0E1B2E),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xFFD6DAE1)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xFFD6DAE1)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xFF1A2E4F), width: 1.5),
          ),
          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            elevation: 0,
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
        ),
        cardTheme: CardThemeData(
          elevation: 0,
          color: Colors.white,
          margin: const EdgeInsets.all(0),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        ),
        chipTheme: ChipThemeData(
          backgroundColor: const Color(0xFFE7ECF3),
          labelStyle: GoogleFonts.ibmPlexSans(
            color: const Color(0xFF1A2E4F),
            fontWeight: FontWeight.w600,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
        ),
      ),
      home: const InputFieldsContainer(),
    );
  }
}

class InputFieldsContainer extends StatefulWidget {
  const InputFieldsContainer({Key? key}) : super(key: key);

  @override
  _InputFieldsContainerState createState() => _InputFieldsContainerState();
}

class _InputFieldsContainerState extends State<InputFieldsContainer> {
  final TextEditingController _nicknameController1 = TextEditingController();
  final TextEditingController _nicknameController2 = TextEditingController();
  final TextEditingController _nicknameController3 = TextEditingController();
  final TextEditingController _nicknameController4 = TextEditingController();


  final TextEditingController _gameCountController = TextEditingController();

  final List<String> gameTypes = ['모든 경기', '승', '패']; // 선택 가능한 경기 종류
  String? selectedGameType = '모든 경기' ; // 선택된 경기 종류를 저장할 변수
  int? _gameCount = 10; // 경기 수를 저장할 변수

  final ScrollController _scrollController = ScrollController();

  bool condition = false;

  List<String> _priorDataSet = [];

  String _matchType = "공식경기";// matchType
  final Map<String, int> matchTypes = {
    "리그 친선": 30,
    "클래식 1on1(친구랑 하는 거)": 40,
    "공식경기": 50,
    "감독모드": 52,
    "공식 친선": 60,
    // "볼타 친선": 204,
    // "볼타 공식": 214,
    // "볼타 AI대전": 224,
    // "볼타 커스텀": 234,
  };



  @override
  void initState(){
    super.initState();
    loadStringList();
    GetDictionary();
  }

  void GetDictionary() async {
    await getName();
    await getPosition();
  }

  void _showOptionsModal(BuildContext context, TextEditingController controller) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true, // 키보드와 충돌 방지
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom, // 키보드 높이만큼 패딩 추가
          ),
          child: DraggableScrollableSheet(
            expand: false,
            maxChildSize: 0.6, // 화면의 최대 60% 차지
            minChildSize: 0.2,
            initialChildSize: 0.4,
            builder: (_, scrollController) {
              return Column(
                children: [
                  // "직접 입력"을 위한 텍스트 필드
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: TextField(
                      autofocus: true, // 자동으로 포커스 설정
                      decoration: const InputDecoration(
                        hintText: "닉네임을 입력하시면 됩니다.",
                        border: OutlineInputBorder(),
                      ),
                      onSubmitted: (value) {
                        if (value.isNotEmpty) {
                          controller.text = value;
                          Navigator.pop(context); // Bottom Sheet 닫기
                        }
                      },
                    ),
                  ),
                  Expanded(
                    child: ListView.builder(
                      controller: scrollController,
                      itemCount: _priorDataSet.length,
                      itemBuilder: (context, index) {
                        return ListTile(
                          title: Text(_priorDataSet[index]),
                          onTap: () {
                            controller.text = _priorDataSet[index];
                            Navigator.pop(context); // Bottom Sheet 닫기
                            // 키보드 내림
                            FocusScope.of(context).unfocus();
                          },
                        );
                      },
                    ),
                  ),
                ],
              );
            },
          ),
        );
      },
    );
  }

  Future<void> loadStringList() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    List<String> loadedList = prefs.getStringList('myStringListKey') ?? [];
    setState(() {
      _priorDataSet = loadedList;
    });
  }
  // List<String> 저장
  Future<void> saveStringList(List<String> list) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('myStringListKey', list);
  }

  Widget buildInputField({
    required String labelText,
    required String hintText,
    required TextEditingController controller,
    required FocusNode focusNode,
    required GlobalKey textFieldKey,
  }) {

    return Row(
      children: [
        Text(
          '$labelText: ',
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        Expanded(
          child: Container(
            key: textFieldKey,
            child: TextField(
              controller: controller,
              focusNode: focusNode,
              decoration: InputDecoration(
                border: const OutlineInputBorder(),
                hintText: hintText,
              ),
              onTap: (){
              },
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _onButtonPressed() async {
    if(!condition){
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: const Text('불충분'),
            content: const Text('빈칸이 있습니다.'),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop(); // 팝업창 닫기
                },
                child: const Text('확인'),
              ),
            ],
          );
        },
      );
    } else if(!(await isName(context, _nicknameController1.text))) {
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: Text("알림"),
            content: Text(
              "${_nicknameController1.text}의 문제가 있습니다.",
              style: TextStyle(fontSize: 16), // 메시지의 크기 조정
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop(); // 다이얼로그 닫기
                },
                child: Text("확인"),
              ),
            ],
          );
        },
      );
    }else if(!(await isName(context, _nicknameController2.text))) {
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: Text("알림"),
            content: Text(
              "${_nicknameController2.text}의 문제가 있습니다.",
              style: TextStyle(fontSize: 16), // 메시지의 크기 조정
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop(); // 다이얼로그 닫기
                },
                child: Text("확인"),
              ),
            ],
          );
        },
      );
    } else if(!(await isName(context, _nicknameController3.text))) {
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: Text("알림"),
            content: Text(
              "${_nicknameController3.text}의 문제가 있습니다.",
              style: TextStyle(fontSize: 16), // 메시지의 크기 조정
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop(); // 다이얼로그 닫기
                },
                child: Text("확인"),
              ),
            ],
          );
        },
      );
    } else if(!(await isName(context, _nicknameController4.text))) {
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: Text("알림"),
            content: Text(
              "${_nicknameController4.text}의 문제가 있습니다.",
              style: TextStyle(fontSize: 16), // 메시지의 크기 조정
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop(); // 다이얼로그 닫기
                },
                child: Text("확인"),
              ),
            ],
          );
        },
      );
    } else {
        String nickname = _nicknameController1.text;
        String gameType = selectedGameType!;
        int? gameCount = _gameCount;
        String nickname2 = _nicknameController2.text;
        String nickname3 = _nicknameController3.text;
        String nickname4 = _nicknameController4.text;
        int? matchType = matchTypes[_matchType];

        // 데이터 저장
        String all = nickname + " " + nickname2 + " " + nickname3 + " " + nickname4;
        List<String> alls = all.split(" ").where((element) => element.trim().isNotEmpty).toList();
        _priorDataSet.addAll(alls);
        _priorDataSet = _priorDataSet.toSet().toList(); // 중복 제거
        saveStringList(_priorDataSet);

        several_match_ids.clear();

        // Navig장tor를 사용하여 두 번째 화면으로 이동
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => SecondScreen(
              nickname: nickname,
              gameType: gameType,
              gameCount: gameCount,
              nickname2: nickname2,
              nickname3: nickname3,
              nickname4: nickname4,
              matchType: matchType,
            ),
          ),
        );
    }
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("FC Online Data Center"),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: CircleAvatar(
              radius: 16,
              backgroundColor: const Color(0xFFE7ECF3),
              child: Icon(
                Icons.analytics_outlined,
                color: const Color(0xFF1A2E4F),
                size: 18,
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
          child: FullWidthBannerAd(
            bannerAd: AdManager.instance.firstScreenAd,
          ),
        ),
      ),
      body: GestureDetector(

        onTap: () => FocusScope.of(context).unfocus(),
        child: SingleChildScrollView(
          controller: _scrollController,
          reverse: true,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                    const SizedBox(height: 6),
                    const SizedBox(height: 6),
                    Text(
                      "Analysis Setup",
                      style: GoogleFonts.ibmPlexSans(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF0E1B2E),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                const Icon(Icons.sports_soccer, color: Color(0xFF1A2E4F)),
                                const SizedBox(width: 8),
                                Text(
                                  '경기 종류',
                                  style: GoogleFonts.ibmPlexSans(fontSize: 14),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: DropdownButtonFormField<String>(
                                    value: _matchType,
                                    isExpanded: true,
                                    onChanged: (String? newValue) {
                                      setState(() {
                                        _matchType = newValue!;
                                      });
                                    },
                                    items: matchTypes.keys.map((String matchType) {
                                      return DropdownMenuItem<String>(
                                        value: matchType,
                                        child: Text(matchType),
                                      );
                                    }).toList(),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            Row(
                              children: [
                                const Icon(Icons.filter_alt_outlined, color: Color(0xFF1A2E4F)),
                                const SizedBox(width: 8),
                                Text(
                                  '경기 결과',
                                  style: GoogleFonts.ibmPlexSans(fontSize: 14),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: DropdownButtonFormField<String>(
                                    value: selectedGameType,
                                    isExpanded: true,
                                    onChanged: (String? newValue) {
                                      setState(() {
                                        selectedGameType = newValue;
                                      });
                                    },
                                    items: gameTypes.map((String gameType) {
                                      return DropdownMenuItem<String>(
                                        value: gameType,
                                        child: Text(gameType),
                                      );
                                    }).toList(),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            Row(
                              children: [
                                const Icon(Icons.confirmation_number_outlined, color: Color(0xFF1A2E4F)),
                                const SizedBox(width: 8),
                                Text(
                                  '경기 수',
                                  style: GoogleFonts.ibmPlexSans(fontSize: 14),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: TextField(
                                    controller: _gameCountController,
                                    keyboardType: TextInputType.number,
                                    onChanged: (value){
                                      try {
                                        _gameCount = int.parse(value);
                                      } catch(e){
                                        _gameCount = null;
                                      }
                                    },
                                    decoration: const InputDecoration(
                                      hintText: '경기 수(100경기 이하)',
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        Text(
                          "Players",
                          style: GoogleFonts.ibmPlexSans(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF0E1B2E),
                          ),
                        ),
                        const Spacer(),
                        OutlinedButton.icon(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const RankWebViewPage(),
                              ),
                            );
                          },
                          icon: const Icon(Icons.open_in_new, size: 16),
                          label: const Text('랭킹 페이지 열기'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: [
                            TextField(
                              controller: _nicknameController1,
                              onTap: () => _showOptionsModal(context, _nicknameController1),
                              decoration: const InputDecoration(
                                labelText: "구단주 명",
                                hintText: "닉네임을 입력하세요(필수)",
                              ),
                            ),
                            const SizedBox(height: 12),
                            TextField(
                              controller: _nicknameController2,
                              onTap: () => _showOptionsModal(context, _nicknameController2),
                              decoration: const InputDecoration(
                                labelText: "구단주 명",
                                hintText: "닉네임을 입력하세요",
                              ),
                            ),
                            const SizedBox(height: 12),
                            TextField(
                              controller: _nicknameController3,
                              onTap: () => _showOptionsModal(context, _nicknameController3),
                              decoration: const InputDecoration(
                                labelText: "구단주 명",
                                hintText: "닉네임을 입력하세요",
                              ),
                            ),
                            const SizedBox(height: 12),
                            TextField(
                              controller: _nicknameController4,
                              onTap: () => _showOptionsModal(context, _nicknameController4),
                              decoration: const InputDecoration(
                                labelText: "구단주 명",
                                hintText: "닉네임을 입력하세요",
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () {
                              clearSharedPreferences();
                              _priorDataSet = [];
                            },
                            icon: const Icon(Icons.refresh),
                            label: const Text('메모리 초기화'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () {
                              FocusScope.of(context).unfocus();
                              String nickname = _nicknameController1.text;
                              int? gameCount = _gameCount;
                              if(nickname == null || nickname == "" || gameCount == null) condition = false;
                              else condition = true;
                              _onButtonPressed();
                            },
                            icon: const Icon(Icons.analytics),
                            label: const Text('조회'),
                          ),
                        ),
                      ],
                    )
              ],
            ),
          ),
        ),
      ),
    );
  }
}



Future<bool> isName(BuildContext context, String nickname) async {
  if(nickname == "") return true;
  // Properly URL-encode nicknames (including Korean/space characters)
  final uri = Uri.parse(API_URL).replace(queryParameters: {
    'nickname': nickname.trim(),
  });
  try {
    final response = await http.get(
      uri,
      headers: {
        'x-nxopen-api-key': API_KEY,
      },
    );

    if (response.statusCode == 200) {
      return true;
    } else if (response.statusCode == 404) {
      return false;
    } else {
      // 기타 오류 처리, include response.body for debugging
      throw Exception('Failed to load data: ${response.statusCode} / ${response.body}');
    }
  } catch (e) {
    print("Error occurred: $e");
    return false;
  }
}
