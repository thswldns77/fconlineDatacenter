import 'dart:convert'; // JSON 처리를 위한 패키지
import 'package:flutter/material.dart';
import 'package:flutter_fconline/StatsofMatches.dart';
import 'package:flutter_fconline/playersStats.dart';
import 'package:flutter_fconline/value_compare.dart';
import 'package:http/http.dart' as http; //http 패키지 임포트
import 'package:flutter_fconline/function.dart';



final String API_URL = "https://open.api.nexon.com/fconline/v1/id";
final String match_url = "https://open.api.nexon.com/fconline/v1/user/match?ouid=";
final String match_detail = "https://open.api.nexon.com/fconline/v1/match-detail?matchid=";

Map<String, String> matchDetails = {}; // match_id+'0' or +'1', details
Map<String, List<String>> several_match_ids= {}; // nickname, match_ids +'0' or +'1'
Map<String, Map<String, double>> indexes = {}; // index, [nickname, rate]
Map<String, Map<String, double>> nameAndrates = {}; // nickname, [index, rates]
Map<String, String> time_opponent_data = {}; // match_id+'0' or +'1, time opponent result

List<String> victory = []; // matchid
List<String> defeat = []; // matchid



List<String> rateData = [
  "슛 수",
  "골 전환율",
  "패스 성공률",
  "짧은 패스 성공률",
  "롱 패스 성공률",
  "바운싱 로빙 패스 성공률",
  "드리븐 그라운드 패스 성공률",
  "스루 패스 성공률",
  "로빙 스루 패스 성공률",
  "블록 성공률",
  "태클 성공률",
  "승률",
  "드리블 거리",
  "점유율",
];

double? font_size = 10;
class SecondScreen extends StatelessWidget {
  final String nickname;
  final String gameType;
  final int? gameCount;
  final String nickname2;
  final String nickname3;
  final String nickname4;
  final int? matchType;

  SecondScreen({required this.nickname, required this.gameType, required this.gameCount, required this.nickname2, required this.nickname3,required this.nickname4, required this.matchType});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          title: Text('FC Online Data Center')
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            SizedBox(height: 50,),

            GraphExample(nickname: nickname, nickname2: nickname2,
                nickname3: nickname3, nickname4: nickname4, gameResult: gameType, matchType: matchType, gameCount: gameCount,),
            SizedBox(height: 10,),
            FullWidthBannerAd(
                bannerAd: AdManager.instance.SecondScreenBAd,
                sidePadding: 10.0
            ),

            Spacer(), // 이 Spacer가 위젯 사이의 남은 공간을 차지합니다.
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton(
                  onPressed: () {
                    several_match_ids.clear();
                    Navigator.pop(context);
                  },
                  child: Text('이전 화면으로 돌아가기'),
                ),
              ],
            ),

            SizedBox(height: 20),
          ],

        ),


      ),
    );
  }
}
class GraphExample extends StatefulWidget {

  final String nickname;
  final String nickname2;
  final String nickname3;
  final String nickname4;
  final String gameResult;

  final int? gameCount;
  final int? matchType;

  GraphExample({required this.nickname, required this.nickname2,
    required this.nickname3, required this.nickname4, required this.gameResult, required this.matchType, required this.gameCount,}); // 생성자로 값 전달

  @override
  _GraphExampleState createState() => _GraphExampleState();
}

class _GraphExampleState extends State<GraphExample> {
  bool showGraph = false; // 그래프 표시 여부
  late Map<String, double> rates2;
  String nickname ="";
  bool multiplayer = true;
  bool resultCompare = false;
  List<Map<String, dynamic>> comparisonData = [];
  bool showGraph_compare = false;
  Map<String, double> player1_g = {};
  Map<String, double> player2_g = {};


  Map<String, double> victoryRates = {};
  Map<String, double> defeatRates = {};
  int vic = 0;
  int def = 0;

  List<Map<String, dynamic>> compare(Map<String, double> victoryRates, Map<String, double> defeatRates){
    List<Map<String, dynamic>> comparisonData = victoryRates.keys.map((key) {
      double victoryValue = victoryRates[key] ?? 0.0;
      double defeatValue = defeatRates[key] ?? 0.0;
      double difference = victoryValue - defeatValue;
      return {
        "key": key,
        "victory": victoryValue,
        "defeat": defeatValue,
        "difference": difference,
      };
    }).toList();

    return comparisonData;
  }


  @override
  void initState() {
    // TODO: implement initState
    super.initState();

    matchDetails = {}; // match_id, details
    several_match_ids= {}; // nickname, match_ids
    indexes = {}; // index, [nickname, rate]
    nameAndrates = {}; // nickname, [index, rates]
    time_opponent_data = {}; // match_id, time opponent result

    for(int i = 0; i < rateData.length; i++){
      indexes[rateData[i]] = {};
    }
    if(widget.nickname2 == ''){
      several_match_ids[widget.nickname] = [];
      loadData(widget.nickname);
      chartData(widget.nickname);
      setState(() {
        multiplayer = false;
      });
    }else if(widget.nickname3 == ''){
      several_match_ids[widget.nickname] = [];
      several_match_ids[widget.nickname2] = [];
      loadData(widget.nickname);
      loadData(widget.nickname2);
    } else if(widget.nickname4 == ''){
      several_match_ids[widget.nickname] = [];
      several_match_ids[widget.nickname2] = [];
      several_match_ids[widget.nickname3] = [];
      loadData(widget.nickname);
      loadData(widget.nickname2);
      loadData(widget.nickname3);
    } else{
      several_match_ids[widget.nickname] = [];
      several_match_ids[widget.nickname2] = [];
      several_match_ids[widget.nickname3] = [];
      several_match_ids[widget.nickname4] = [];
      loadData(widget.nickname);
      loadData(widget.nickname2);
      loadData(widget.nickname3);
      loadData(widget.nickname4);
    }

    resultCompare = false;
    setState(() {
      nickname = widget.nickname;
    });

  }
  int _loadingCounter = 0;

  Future<void> loadData(String nickname) async {

    try{
      String id = await loadUserId(nickname); // 첫 번째 API 호출
      // 첫 번째 호출 시 로딩창 띄우기
      if (_loadingCounter == 0) {
        showLoadingDialog(context);
      }
      _loadingCounter++; // 로딩 카운터 증가

      await loadgetMatchId(id, nickname); // 두 번째 API 호출
    }catch(e){
      print("Error loading data: $e");
    } finally{
      _loadingCounter--; // 작업 완료 후 카운터 감소

      // 모든 작업이 끝나면 로딩창 닫기
      if(_loadingCounter == 0){
        Navigator.of(context).pop(); // 로딩창 닫기
      }
    }

  }

  Future<String> loadUserId(String nickname) async {
    final userId = await UserId(context, nickname);
    return userId;
  }

  Future<void> loadgetMatchId(String id, String nickname) async {
    await getMatchId(id, widget.gameResult, widget.gameCount, nickname, widget.matchType, context);
    chartData(nickname);
  }


  @override
  Widget build(BuildContext context) {
    if(widget.gameResult == '모든 경기'){
      setState(() {
        resultCompare = true;
      });
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // 상단에 스피너 배치
        if(multiplayer)
          FullWidthBannerAd(
            bannerAd: AdManager.instance.SecondScreenAd,
          ),
          SizedBox(height: 10,),

        if(multiplayer)
          Card(
            elevation: 1,
            margin: EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ElevatedButton(
                       onPressed: (){
                         Navigator.push(
                           context,
                           MaterialPageRoute(
                             builder: (context) => ValueCompare(
                               nickname: widget.nickname,
                               nickname2: widget.nickname2,
                               nickname3: widget.nickname3,
                               nickname4: widget.nickname4,
                             ),
                           ),
                         );
                       },
                       child: Text('상대 비교'),
                     ),
                    ],
                  )
                ],
              ),
            )
          ),
        if(multiplayer)
          Card(
            elevation: 1,
            margin: EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                  children:[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Spinner(
                            items: several_match_ids.keys.toList(),
                            onChanged:  (value) {
                            nickname = value;
                            print('Selected value: $value');
                          },
                        ),
                      ]
                    )
                  ]
              )
            )
          ),

        SizedBox(
          height: multiplayer ? 0 : 200, // multiplayer가 false일 때만 높이 15 적용
        ),
        if(!multiplayer)
          FullWidthBannerAd(
            bannerAd: AdManager.instance.SecondScreenAd,
          ),
          SizedBox(height: 10,),
        Card(
          elevation: 2,
          margin: EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                Row(
                  children: [
                    ElevatedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => PlayersStats(
                              nickname: nickname,
                              several_match_ids: several_match_ids, //  nickname, match_ids +'0' or +'1'
                              matchDetails: matchDetails,           // match_id+'0' or +'1', details
                              time_opponent_data: time_opponent_data, // match_id+'0' or +'1, time opponent result
                            ),
                          ),
                        );
                      },
                      child: Text(' 한 경기 선수 스탯'),
                    ),
                    SizedBox(width: 15,),
                    ElevatedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => Statsofmatches(
                              nickname: nickname,
                              several_match_ids: several_match_ids,
                              matchDetails: matchDetails,
                            ),
                          ),
                        );
                      },
                      child: Text('선수의 평균 스탯'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),

        // 전반적인 스탯과 승패 비교 버튼
        Card(
          elevation: 2,
          margin: EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                ElevatedButton(
                  onPressed: () {
                    setState(() {
                     // showGraph = true;
                      rates2 = nameAndrates[nickname]!;
                      showDialog(
                        context: context,
                        builder: (BuildContext context) {
                          return AlertDialog(
                            title: Text(
                              "전반적인 경기 스탯",
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            content: Container(
                              width: MediaQuery.of(context).size.width * 0.8,
                              height: MediaQuery.of(context).size.height * 0.6,
                              child: SingleChildScrollView(
                                child: Column(
                                  children: rates2.entries.map((entry) {
                                    return Container(
                                      padding: EdgeInsets.symmetric(vertical: 10.0, horizontal: 8.0),
                                      decoration: BoxDecoration(
                                        border: Border(
                                          bottom: BorderSide(
                                            color: Colors.grey.shade300,
                                            width: 2.0,
                                          ),
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            entry.key,
                                            style: TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                          Container(
                                            padding: EdgeInsets.symmetric(
                                              horizontal: 12.0,
                                              vertical: 4.0,
                                            ),
                                            decoration: BoxDecoration(
                                              color: Colors.blue.shade50,
                                              borderRadius: BorderRadius.circular(12),
                                            ),
                                            child: Text(
                                              entry.value.toStringAsFixed(1),
                                              style: TextStyle(
                                                fontSize: 14,
                                                color: Colors.blue.shade700,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                                  }).toList(),
                                ),
                              ),
                            ),
                            actions: [
                              TextButton(
                                onPressed: () {
                                  Navigator.of(context).pop();
                                },
                                child: Text('확인'),
                              ),
                            ],
                          );
                        },
                      );


                    });
                  },
                  child: Text('전반적인 경기 스탯'),
                ),
                SizedBox(width: 15,),
                if (resultCompare)
                  ElevatedButton(
                    onPressed: () {
                      setState(() {
                        vic = getResult();
                        def = victory.length - vic;
                        victoryRates = cal_vic_deaf(matchDetails, victory, widget.nickname); // 이건 문제가 없음
                        defeatRates = cal_vic_deaf(matchDetails, defeat, widget.nickname); // 이게 문제가 남
                        comparisonData = compare(victoryRates, defeatRates);

                        showDialog(
                          context: context,
                          builder: (BuildContext context) {
                            const headerTextStyle = TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.black,
                            );


                            const contentTextStyle = TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            );

                            Widget buildHeaderRow() {
                              return Container(
                                padding: const EdgeInsets.symmetric(vertical: 8.0),
                                decoration: BoxDecoration(
                                  border: Border(
                                    bottom: BorderSide(
                                      color: Colors.grey.shade300,
                                      width: 2.0,
                                    ),
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Expanded(flex: 3, child: Text('스탯 이름', textAlign: TextAlign.center, style: headerTextStyle)),
                                    Expanded(flex: 2, child: Text('승', textAlign: TextAlign.center, style: headerTextStyle)),
                                    Expanded(flex: 2, child: Text('패', textAlign: TextAlign.center, style: headerTextStyle)),
                                    Expanded(flex: 2, child: Text('차이', textAlign: TextAlign.center, style: headerTextStyle)),
                                  ],
                                ),
                              );
                            }

                            Widget buildStatRow(Map<String, dynamic> entry) {
                              return Container(
                                padding: EdgeInsets.symmetric(vertical: 10.0, horizontal: 8.0),
                                decoration: BoxDecoration(
                                  border: Border(
                                    bottom: BorderSide(
                                      color: Colors.grey.shade300,
                                      width: 2.0,
                                    ),
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Expanded(flex: 3, child: Text(entry['key'], textAlign: TextAlign.center, style: contentTextStyle)),
                                    Expanded(flex: 2, child: Text(entry['victory'].toStringAsFixed(1), textAlign: TextAlign.center, style: contentTextStyle)),
                                    Expanded(flex: 2, child: Text(entry['defeat'].toStringAsFixed(1), textAlign: TextAlign.center, style: contentTextStyle)),
                                    Expanded(
                                      flex: 2,
                                      child: Text(
                                        entry['difference'].toStringAsFixed(1),
                                        textAlign: TextAlign.center,
                                        style: contentTextStyle.copyWith(
                                          color: entry['difference'] > 0
                                              ? Colors.red.shade700
                                              : entry['difference'] < 0
                                              ? Colors.blue.shade700
                                              : Colors.black,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }

                            return AlertDialog(
                              title: Text(
                                '비교',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              content: SizedBox(
                                height: 500,
                                child: Column(
                                  children: [
                                    buildHeaderRow(),
                                    Expanded(
                                      child: SingleChildScrollView(
                                        child: Column(
                                          children: comparisonData.map<Widget>(buildStatRow).toList(),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () {
                                    Navigator.of(context).pop();
                                  },
                                  child: Text(
                                    '닫기',
                                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.blue.shade700),
                                  ),
                                ),
                              ],
                            );
                          },
                        );

                      });
                    },
                    child: Text('      승패 비교     '),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
  int getResult() {
    int a = 0;
    for(int i = 0; i < victory.length; i++){
      String? d =  matchDetails[victory[i]];
      final matchInfo = json.decode(d as String);

      if(matchInfo['nickname'] == widget.nickname){
        a++;
      }
    }
    return a;
  }
}


//팝업창 - 비교
void showMyDialog(BuildContext context, String choice) {
  Map<String, double>? comparison = indexes[choice];

  showDialog(
    context: context,
    builder: (BuildContext context) {
      return AlertDialog(
        title: Text(
          choice,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Container(
          width: 300,
          height: 200,
          child: SingleChildScrollView(
            child: Column(
              children: comparison!.entries.map((entry) {
                return Container(
                  padding: EdgeInsets.symmetric(vertical: 10.0, horizontal: 8.0),
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(
                        color: Colors.grey.shade300,
                        width: 1.0,
                      ),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        entry.key,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 12.0,
                          vertical: 4.0,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.blue.shade50,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          entry.value.toStringAsFixed(1),
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.blue.shade700,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
            },
            child: Text('확인'),
          ),
        ],
      );
    },
  );

}

Future<String> UserId(BuildContext context, String nickname) async {
  String requestUrl = '$API_URL?nickname=${nickname}';
  var sharedData = await loadShared(nickname);

  if (sharedData != null) {
    print("이미 id 존재 <- ${nickname}");
    return sharedData;
  }

  try {
    print("id 존재 x <- ${nickname}");
    final response = await http.get(
      Uri.parse(requestUrl),
      headers: {
        'x-nxopen-api-key': '$API_KEY',
      },
    );

    if (response.statusCode == 200) {
      // 성공적으로 데이터 가져오기
      final data = json.decode(response.body)["ouid"];
      saveShared(nickname, data);
      return data;
    } else if (response.statusCode == 404) {
      _showErrorDialog(context, "error");
      return '';
    } else {
      // 기타 오류 처리
      throw Exception('Failed to load data: ${response.statusCode}');
    }
  } catch (e) {
    _showErrorDialog(context, "닉네임에 오류가 있습니다.");
    print("Error occurred: $e");
    return 'Error: $e';
  }
}


void _showErrorDialog(BuildContext context, String message) {
  showDialog(
    context: context,
    builder: (BuildContext context) {
      return AlertDialog(
        title: Text("알림"),
        content: Text(
            message,
            style: TextStyle(fontSize: 16), // 메시지의 크기 조정
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop(); // 다이얼로그 닫기
              Navigator.of(context).pop(); // 이전 화면으로 돌아가기
            },
            child: Text("확인"),
          ),
        ],
      );
    },
  );
}


Future getMatchId(String id, String gametype, int? gameCount, String nickname, int? matchType, BuildContext context) async {

  victory = [];
  defeat = [];
  String requestUrl = '${match_url}${id}&matchtype=${matchType}&offset=0&limit=100';
  try{
    final response = await http.get(Uri.parse(requestUrl),
        headers: {
          'x-nxopen-api-key' : '$API_KEY',
        });
    if(response.statusCode == 200){

      // 성공적으로 데이터 가져오기
      String data = response.body;
      int n = 0;
      final datajson = jsonDecode(data);
      for(int i = 0; i < 100; i++){
        final matchid = datajson[i];
        if(n >= gameCount!) break;
        var player1 = await loadShared(matchid+"0");
        var player2 = await loadShared(matchid+"1");
        var time = await loadShared("0" + matchid); // time,opponent
        if(player1 != null && player2 != null && time != null){
          time_opponent_data.putIfAbsent(matchid+"0", () => time);
          time_opponent_data.putIfAbsent(matchid+"1", () => time);
          final player1_data = json.decode(player1);
          final player2_data = json.decode(player2);

          if(player1_data['nickname'] == nickname){

            if(gametype != '모든 경기' && player1_data['matchDetail']['matchResult'] != gametype){
              continue;
            }

            if(player1_data['matchDetail']['matchResult'] == '승'){
              victory.add(matchid+"0");
              defeat.add(matchid+"1");
            }else if(player1_data['matchDetail']['matchResult'] == '패'){
              victory.add(matchid+"1");
              defeat.add(matchid+"0");
            }

            matchDetails.putIfAbsent(matchid+"0", () => player1);
            matchDetails.putIfAbsent(matchid+"1", () => player2);

            print('${matchid}----->${n+1}번째 - 이미');
            several_match_ids[nickname]?.add(matchid + "0");
            n++;
          }else{
            if(gametype != '모든 경기' && player2_data['matchDetail']['matchResult'] != gametype){
              continue;
            }
            // 이거 그냥 바로 detail까지 가져와도 될 듯?
            if(player2_data['matchDetail']['matchResult'] == '승'){
              victory.add(matchid+"1");
              defeat.add(matchid+"0");
            }else if(player2_data['matchDetail']['matchResult'] == '패'){
              victory.add(matchid+"0");
              defeat.add(matchid+"1");
            }

            matchDetails.putIfAbsent(matchid+"0", () => player1);
            matchDetails.putIfAbsent(matchid+"1", () => player2);
            print('${matchid}----->${n+1}번째 - 이미');
            several_match_ids[nickname]?.add(matchid + "1");
            n++;
          }

        }else if(await WantResult(matchid, nickname, gametype)){
          print('${matchid}----->${n+1}번째');
          n++;
        }
      }
    } else {
      // 오류 처리
      throw Exception('Failed to load data: ${response.statusCode}');
    }

  } catch(e){
    print("2Error occurred: $e");
    return 'Error: $e';
  }
}


Future<bool> WantResult(String matchid, String nickname, String gametype) async {
  int waitTime = 1000; // 초기 대기 시간 (밀리초 단위)
  int attempt = 1;

  String requestUrl = '${match_detail}${matchid}';
  while (true) {
    try {
      final response = await http.get(
        Uri.parse(requestUrl),
        headers: {
          'x-nxopen-api-key': API_KEY,
        },
      );

      if (response.statusCode == 200) {
        String storeType = "0"; // '0' + 1 = '1'?
        String storeType_opponent = "1";

        // 성공적으로 데이터 가져오기
        String data = response.body;
        Map<String, dynamic> allJson = json.decode(data);
        Map<String, dynamic> matchInfo = allJson['matchInfo'][0];
        Map<String, dynamic> matchInfo_opponent = allJson['matchInfo'][1];

        // 상대방
        String opponent = allJson['matchInfo'][1]['nickname'];

        if (matchInfo['nickname'] != nickname) {

          storeType = "1"; // '0' + 1 = '1'?
          storeType_opponent = "0";


          matchInfo = allJson['matchInfo'][1];
          matchInfo_opponent = allJson['matchInfo'][0];
          // 상대방
          opponent = allJson['matchInfo'][0]['nickname'];


        }
        String player1 = json.encode(matchInfo);
        String player2 = json.encode(matchInfo_opponent);
        print(matchInfo['nickname']);
        final myResult = matchInfo['matchDetail']['matchResult'];
        int end = matchInfo['matchDetail']['matchEndType'];
        if (end != 0) {
          return false;
        } else if (gametype == '모든 경기' || gametype == myResult) {
          // 캐시 저장 (추후 처리)
          String myId = matchid+storeType;
          String opponentId = matchid+storeType_opponent;

          saveShared(myId, player1);
          saveShared(opponentId, player2);


          // 경기 날짜 & 상대방 확인
          int o = allJson['matchInfo'][0]['shoot']['goalTotalDisplay'];
          int t = allJson['matchInfo'][1]['shoot']['goalTotalDisplay'];
          String time_opponet = convertToKSTFormatted(allJson['matchDate']) + " ${allJson['matchInfo'][0]['nickname']} vs ${allJson['matchInfo'][1]['nickname']} ${o}:${t} ${myResult}"; // 간단한 연결은 StringBuffer 안써도 됨
          matchDetails.putIfAbsent(myId, () => player1);
          matchDetails.putIfAbsent(opponentId, () => player2);

          time_opponent_data.putIfAbsent(matchid+"0", () => time_opponet);
          time_opponent_data.putIfAbsent(matchid+"1", () => time_opponet);
          saveShared("0" + matchid, time_opponet);

          if(myResult == '승'){
            victory.add(myId);
            defeat.add(opponentId);
          }else if(myResult =='패'){
            defeat.add(myId);
            victory.add(opponentId);
          }

          several_match_ids[nickname]?.add(myId);
          return true;
        } else {
          return false;
        }
      } else if (response.statusCode == 429) {
        print('Received 429, retrying after wait time: ${waitTime} ms');

        // `Retry-After` 헤더 가져오기
        final retryAfter = response.headers['Retry-After'];
        if (retryAfter != null) {
          waitTime = int.parse(retryAfter) * 1000; // 초 단위에서 밀리초로 변환
        }

        await Future.delayed(Duration(milliseconds: waitTime));

        // 지수형 백오프
        waitTime *= 2;
        attempt++;

        // 재시도 횟수 초과
        if (attempt > 5) {
          print('재시도 횟수를 초과하였습니다.');
          return false;
        }
      } else {
        // 다른 상태 코드 오류 처리
        throw Exception('Failed to load data: ${response.statusCode}');
      }
    } catch (e) {
      print("Error occurred: $e");
      return false;
    }
  }
}

void chartData(String nickname){
  List<String> matchIds = several_match_ids[nickname]!;
  // 해당 지표가 경기에 한 번이라도 나온 경기 수 (한 번도 해당 지표가 경기 중에 나오지 않는다면 그건 성공률 계산 제외)
  List<String> countData = [
    "count_shoot",
    "count_goalConversion",
    "count_pass",
    "count_shortPass",
    "count_longPass",
    "count_bouncing",
    "count_driven",
    "count_through",
    "count_lobbedThrough",
    "count_block",
    "count_tackle"
  ];

  List<String> shootData = [
    "shootTotal", "effectiveShootTotal", "shootOutScore", "goalTotal", "goalTotalDisplay",
    "ownGoal", "shootHeading", "shootFreekick", "goalFreekick", "shootInPenalty",
    "goalInPenalty", "shootOutPenalty", "goalOutPenalty", "shootPenaltyKick", "goalPenaltyKick"
  ];
// 패스 관련 데이터
  List<String> passData = [
    "passTry", "passSuccess",
    "shortPassTry", "shortPassSuccess",
    "longPassTry", "longPassSuccess",
    "bouncingLobPassTry", "bouncingLobPassSuccess",
    "drivenGroundPassTry", "drivenGroundPassSuccess",
    "throughPassTry", "throughPassSuccess",
    "lobbedThroughPassTry", "lobbedThroughPassSuccess"
  ];

// 수비 관련 데이터
  List<String> defenceData = [
    "blockTry", "blockSuccess",
    "tackleTry", "tackleSuccess"
  ];

// matchDetail 데이터
  List<String> etcData = [
    "matchResult", "dribble", "possession"
  ];

  // 카운터 변수 초기화
  Map<String, int> counts = {};
  for (String c in countData) {
    counts[c] = 0;
  }

  Map<String, double> rates = {};
  for (String rate in rateData) {
    rates[rate] = 0.0;
  }

  Map<String, int> shootDataValue = {};
  for (String i in shootData) {
    shootDataValue[i] = 0;
  }

  Map<String, int> passDataValue = {};
  for (String i in passData) {
    passDataValue[i] = 0;
  }

  Map<String, int> defenceDataValue = {};
  for (String i in defenceData) {
    defenceDataValue[i] = 0;
  }

  Map<String, int> etcDataValue = {};
  for (String i in etcData) {
    etcDataValue[i] = 0;
  }

  for(int i = 0; i < matchIds.length; i++){

    String? d = matchDetails[matchIds[i]];
    final matchInfo = json.decode(d as String);
    var matchDetail = matchInfo['matchDetail'];
    final resultString = matchDetail['matchResult'];
    if(resultString == '승') matchDetail['matchResult'] = 100;
    else matchDetail['matchResult'] = 0;

    // 카운트 증가
    for (int i = 0; i < counts.length; i++) {
      counts[countData[i]] = (counts[countData[i]] ?? 0) + 1;
    }

    // -------- shoot ---------
    Map<String, dynamic>  text3 = matchInfo['shoot'];

    for (String i in shootData) {
      shootDataValue[i] = text3[i]; // Assuming text3[i] is an int
    }

    // -------- pass ------------
    Map<String, dynamic> text4 = matchInfo['pass'];

    for (String i in passData) {
      passDataValue[i] = text4[i]; // Assuming text4[i] is an int
    }

    // -------- defence ----------
    Map<String, dynamic> text5 = matchInfo['defence'];
    for (String i in defenceData) {
      defenceDataValue[i] = text5[i]; // Assuming text5[i] is an int
    }

    // -------- etc ----------
    Map<String, dynamic> text6 = matchInfo['matchDetail'];
    print(text6['dribble']);
    for (String i in etcData) {

      etcDataValue[i] = text6[i]; // Assuming text6[i] is an int
    }
    // couting 하기

    counting(counts, shootDataValue, rates, "count_goalConversion", "shootTotal", "goalTotal", rateData[1]);
    counting(counts, passDataValue, rates, "count_pass", "passTry", "passSuccess", rateData[2]);
    counting(counts, passDataValue, rates, "count_shortPass", "shortPassTry", "shortPassSuccess", rateData[3]);
    counting(counts, passDataValue, rates, "count_longPass", "longPassTry", "longPassSuccess", rateData[4]);
    counting(counts, passDataValue, rates, "count_bouncing", "bouncingLobPassTry", "bouncingLobPassSuccess", rateData[5]);
    counting(counts, passDataValue, rates, "count_driven", "drivenGroundPassTry", "drivenGroundPassSuccess", rateData[6]);
    counting(counts, passDataValue, rates, "count_through", "throughPassTry", "throughPassSuccess", rateData[7]);
    counting(counts, passDataValue, rates, "count_lobbedThrough", "lobbedThroughPassTry", "lobbedThroughPassSuccess", rateData[8]);
    counting(counts, defenceDataValue, rates, "count_block", "blockTry", "blockSuccess", rateData[9]);
    counting(counts, defenceDataValue, rates, "count_tackle", "tackleTry", "tackleSuccess", rateData[10]);

// etc을 어떻게 하지?
    countingEtc(rates, etcDataValue, "matchResult", rateData[11]);
    countingEtc(rates, etcDataValue, "dribble", rateData[12]);
    countingEtc(rates, etcDataValue, "possession", rateData[13]);
    countingEtc(rates, shootDataValue, "shootTotal", rateData[0]);
  }


  for (int i = 0; i < countData.length; i++) {
    rates[rateData[i]] = rates[rateData[i]]! / counts[countData[i]]!;
  }

// etc
  for (int i = countData.length; i < rateData.length; i++) {
    rates[rateData[i]] = rates[rateData[i]]! / matchIds.length;
  }

  for (int i = 0; i < rateData.length; i++) {
    rates[rateData[i]] = (rates[rateData[i]]!.isNaN ? 0 : rates[rateData[i]])!;
    nameAndrates[nickname] = rates;
  }

  for(int i = 0; i < rateData.length; i++){
    indexes[rateData[i]]?[nickname] = rates[rateData[i]]!;
  }
}

void counting(Map<String, int> counts, Map<String, int> dataValue, Map<String, double> rates,
    String countName, String all, String value, String rate) {
  if (dataValue[all] == 0) {
    // all 값이 0이면 카운트를 감소시킴
    counts[countName] = (counts[countName]! - 1);
  } else {
    // 비율 계산 및 업데이트
    rates[rate] = (rates[rate] ?? 0) + ((dataValue[value] ?? 0) / dataValue[all]!) * 100;
  }
}
void countingEtc(Map<String, double> rates, Map<String, int> etcDataValue, String type, String rate) {
  // 해당 type에 대한 값이 존재하는 경우, 비율 업데이트
  rates[rate] = (rates[rate]! + etcDataValue[type]!.toDouble())!;
}


Map<String, double> cal(String nickname){

  List<String> matchIds = several_match_ids[nickname]!;
  // 해당 지표가 경기에 한 번이라도 나온 경기 수 (한 번도 해당 지표가 경기 중에 나오지 않는다면 그건 성공률 계산 제외)
  List<String> countData = [
    "count_shoot",
    "count_goalConversion",
    "count_pass",
    "count_shortPass",
    "count_longPass",
    "count_bouncing",
    "count_driven",
    "count_through",
    "count_lobbedThrough",
    "count_block",
    "count_tackle"
  ];

  List<String> shootData = [
    "shootTotal", "effectiveShootTotal", "shootOutScore", "goalTotal", "goalTotalDisplay",
    "ownGoal", "shootHeading", "shootFreekick", "goalFreekick", "shootInPenalty",
    "goalInPenalty", "shootOutPenalty", "goalOutPenalty", "shootPenaltyKick", "goalPenaltyKick"
  ];
// 패스 관련 데이터
  List<String> passData = [
    "passTry", "passSuccess",
    "shortPassTry", "shortPassSuccess",
    "longPassTry", "longPassSuccess",
    "bouncingLobPassTry", "bouncingLobPassSuccess",
    "drivenGroundPassTry", "drivenGroundPassSuccess",
    "throughPassTry", "throughPassSuccess",
    "lobbedThroughPassTry", "lobbedThroughPassSuccess"
  ];

// 수비 관련 데이터
  List<String> defenceData = [
    "blockTry", "blockSuccess",
    "tackleTry", "tackleSuccess"
  ];

// matchDetail 데이터
  List<String> etcData = [
    "matchResult", "dribble", "possession"
  ];

  // 카운터 변수 초기화
  Map<String, int> counts = {};
  for (String c in countData) {
    counts[c] = 0;
  }

  Map<String, double> rates = {};
  for (String rate in rateData) {
    rates[rate] = 0.0;
  }

  Map<String, int> shootDataValue = {};
  for (String i in shootData) {
    shootDataValue[i] = 0;
  }

  Map<String, int> passDataValue = {};
  for (String i in passData) {
    passDataValue[i] = 0;
  }

  Map<String, int> defenceDataValue = {};
  for (String i in defenceData) {
    defenceDataValue[i] = 0;
  }

  Map<String, int> etcDataValue = {};
  for (String i in etcData) {
    etcDataValue[i] = 0;
  }

  for(int i = 0; i < matchIds.length; i++){

    String? d = matchDetails[matchIds[i]];
    final matchInfo = json.decode(d as String);
    var matchDetail = matchInfo['matchDetail'];
    final resultString = matchDetail['matchResult'];
    if(resultString == '승') matchDetail['matchResult'] = 100;
    else matchDetail['matchResult'] = 0;

    // 카운트 증가
    for (int i = 0; i < counts.length; i++) {
      counts[countData[i]] = (counts[countData[i]] ?? 0) + 1;
    }

    // -------- shoot ---------
    Map<String, dynamic>  text3 = matchInfo['shoot'];

    for (String i in shootData) {
      shootDataValue[i] = text3[i]; // Assuming text3[i] is an int
    }

    // -------- pass ------------
    Map<String, dynamic> text4 = matchInfo['pass'];

    for (String i in passData) {
      passDataValue[i] = text4[i]; // Assuming text4[i] is an int
    }

    // -------- defence ----------
    Map<String, dynamic> text5 = matchInfo['defence'];
    for (String i in defenceData) {
      defenceDataValue[i] = text5[i]; // Assuming text5[i] is an int
    }

    // -------- etc ----------
    Map<String, dynamic> text6 = matchInfo['matchDetail'];

    for (String i in etcData) {
      etcDataValue[i] = text6[i]; // Assuming text6[i] is an int
    }
    // couting 하기

    counting(counts, shootDataValue, rates, "count_goalConversion", "shootTotal", "goalTotal", rateData[1]);
    counting(counts, passDataValue, rates, "count_pass", "passTry", "passSuccess", rateData[2]);
    counting(counts, passDataValue, rates, "count_shortPass", "shortPassTry", "shortPassSuccess", rateData[3]);
    counting(counts, passDataValue, rates, "count_longPass", "longPassTry", "longPassSuccess", rateData[4]);
    counting(counts, passDataValue, rates, "count_bouncing", "bouncingLobPassTry", "bouncingLobPassSuccess", rateData[5]);
    counting(counts, passDataValue, rates, "count_driven", "drivenGroundPassTry", "drivenGroundPassSuccess", rateData[6]);
    counting(counts, passDataValue, rates, "count_through", "throughPassTry", "throughPassSuccess", rateData[7]);
    counting(counts, passDataValue, rates, "count_lobbedThrough", "lobbedThroughPassTry", "lobbedThroughPassSuccess", rateData[8]);
    counting(counts, defenceDataValue, rates, "count_block", "blockTry", "blockSuccess", rateData[9]);
    counting(counts, defenceDataValue, rates, "count_tackle", "tackleTry", "tackleSuccess", rateData[10]);

// etc을 어떻게 하지?
    countingEtc(rates, etcDataValue, "matchResult", rateData[11]);
    countingEtc(rates, etcDataValue, "dribble", rateData[12]);
    countingEtc(rates, etcDataValue, "possession", rateData[13]);
    countingEtc(rates, shootDataValue, "shootTotal", rateData[0]);
  }


  for (int i = 0; i < countData.length; i++) {
    rates[rateData[i]] = rates[rateData[i]]! / counts[countData[i]]!;
  }

// etc
  for (int i = countData.length; i < rateData.length; i++) {
    rates[rateData[i]] = rates[rateData[i]]! / matchIds.length;
  }

  for (int i = 0; i < rateData.length; i++) {
    rates[rateData[i]] = (rates[rateData[i]]!.isNaN ? 0 : rates[rateData[i]])!;
  }

  return rates;
}

Map<String, double> cal_vic_deaf(Map<String, String> matchDetails, List<String> resultList, String nickname){
  List<String> countData = [
    "count_shoot",
    "count_goalConversion",
    "count_pass",
    "count_shortPass",
    "count_longPass",
    "count_bouncing",
    "count_driven",
    "count_through",
    "count_lobbedThrough",
    "count_block",
    "count_tackle"
  ];
// 해당 지표의 비율
  List<String> rateData = [
    "슛 수",
    "골 전환율",
    "패스 성공률",
    "짧은 패스 성공률",
    "롱 패스 성공률",
    "바운싱 로빙 패스 성공률",
    "드리븐 그라운드 패스 성공률",
    "스루 패스 성공률",
    "로빙 스루 패스 성공률",
    "블록 성공률",
    "태클 성공률",
    "드리블 거리",
    "점유율"
  ];

  List<String> shootData = [
    "shootTotal", "effectiveShootTotal", "shootOutScore", "goalTotal", "goalTotalDisplay",
    "ownGoal", "shootHeading", "shootFreekick", "goalFreekick", "shootInPenalty",
    "goalInPenalty", "shootOutPenalty", "goalOutPenalty", "shootPenaltyKick", "goalPenaltyKick"
  ];
// 패스 관련 데이터
  List<String> passData = [
    "passTry", "passSuccess",
    "shortPassTry", "shortPassSuccess",
    "longPassTry", "longPassSuccess",
    "bouncingLobPassTry", "bouncingLobPassSuccess",
    "drivenGroundPassTry", "drivenGroundPassSuccess",
    "throughPassTry", "throughPassSuccess",
    "lobbedThroughPassTry", "lobbedThroughPassSuccess"
  ];

// 수비 관련 데이터
  List<String> defenceData = [
    "blockTry", "blockSuccess",
    "tackleTry", "tackleSuccess"
  ];

// matchDetail 데이터
  List<String> etcData = [
    "dribble", "possession"
  ];

  // 카운터 변수 초기화
  Map<String, int> counts = {};
  for (String c in countData) {
    counts[c] = 0;
  }

  Map<String, double> resultRate = {};
  for (String rate in rateData) {
    resultRate[rate] = 0.0;
  }

  Map<String, int> shootDataValue = {};
  for (String i in shootData) {
    shootDataValue[i] = 0;
  }

  Map<String, int> passDataValue = {};
  for (String i in passData) {
    passDataValue[i] = 0;
  }

  Map<String, int> defenceDataValue = {};
  for (String i in defenceData) {
    defenceDataValue[i] = 0;
  }

  Map<String, int> etcDataValue = {};
  for (String i in etcData) {
    etcDataValue[i] = 0;
  }
  for(int i = 0; i < resultList.length; i++){
    String? d = matchDetails[resultList[i]];
    final matchInfo = json.decode(d as String);

    if(matchInfo['nickname'] != nickname){
      continue;
    }
    var matchDetail = matchInfo['matchDetail'];
    final resultString = matchDetail['matchResult'];
    if(resultString == '승`') {
      matchDetail['matchResult'] = 100;
    }
    else matchDetail['matchResult'] = 0;

    // 카운트 증가
    for (int i = 0; i < counts.length; i++) {
      counts[countData[i]] = (counts[countData[i]] ?? 0) + 1;
    }

    // -------- shoot ---------
    Map<String, dynamic>  text3 = matchInfo['shoot'];

    for (String i in shootData) {
      shootDataValue[i] = text3[i]; // Assuming text3[i] is an int

    }

    // -------- pass ------------
    Map<String, dynamic> text4 = matchInfo['pass'];

    for (String i in passData) {

      passDataValue[i] = text4[i]; // Assuming text4[i] is an int
    }

    // -------- defence ----------
    Map<String, dynamic> text5 = matchInfo['defence'];

    for (String i in defenceData) {

      defenceDataValue[i] = text5[i]; // Assuming text5[i] is an int
    }

    // -------- etc ----------
    Map<String, dynamic> text6 = matchInfo['matchDetail'];
    for (String i in etcData) {

      etcDataValue[i] = text6[i]; // Assuming text6[i] is an int
    }
    // couting 하기

    counting(counts, shootDataValue, resultRate, "count_goalConversion", "shootTotal", "goalTotal", rateData[1]);
    counting(counts, passDataValue, resultRate, "count_pass", "passTry", "passSuccess", rateData[2]);
    counting(counts, passDataValue, resultRate, "count_shortPass", "shortPassTry", "shortPassSuccess", rateData[3]);
    counting(counts, passDataValue, resultRate, "count_longPass", "longPassTry", "longPassSuccess", rateData[4]);
    counting(counts, passDataValue, resultRate, "count_bouncing", "bouncingLobPassTry", "bouncingLobPassSuccess", rateData[5]);
    counting(counts, passDataValue, resultRate, "count_driven", "drivenGroundPassTry", "drivenGroundPassSuccess", rateData[6]);
    counting(counts, passDataValue, resultRate, "count_through", "throughPassTry", "throughPassSuccess", rateData[7]);
    counting(counts, passDataValue, resultRate, "count_lobbedThrough", "lobbedThroughPassTry", "lobbedThroughPassSuccess", rateData[8]);
    counting(counts, defenceDataValue, resultRate, "count_block", "blockTry", "blockSuccess", rateData[9]);
    counting(counts, defenceDataValue, resultRate, "count_tackle", "tackleTry", "tackleSuccess", rateData[10]);

// etc을 어떻게 하지?
    countingEtc(resultRate, etcDataValue, "dribble", rateData[11]);
    countingEtc(resultRate, etcDataValue, "possession", rateData[12]);
    countingEtc(resultRate, shootDataValue, "shootTotal", rateData[0]);
  }
  for (int i = 0; i < countData.length; i++) {
    resultRate[rateData[i]] = resultRate[rateData[i]]! / counts[countData[i]]!;
  }

// etc
  for (int i = countData.length; i < rateData.length; i++) {
    resultRate[rateData[i]] = resultRate[rateData[i]]! / resultList.length;
  }

  for (int i = 0; i < rateData.length; i++) {
    resultRate[rateData[i]] = (resultRate[rateData[i]]!.isNaN ? 0 : resultRate[rateData[i]])!;
  }

  return resultRate;
}
