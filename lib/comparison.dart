import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_fconline/secondScreen.dart';
import 'package:flutter_fconline/analytics_widgets.dart';
import 'package:google_fonts/google_fonts.dart';

class Comparison extends StatelessWidget {
  final List<String> victory; // matchid
  final List<String> defeat; // matchid

  final Map<String, String> matchDetails; // match_id, details
  final String nickname;
  final double font_size;

  const Comparison({
    super.key,
    required this.victory,
    required this.defeat,
    required this.matchDetails,
    required this.nickname,
    this.font_size = 20,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('FC Online Data Center')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          child: StaggeredColumn(
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "승/패 지표 비교",
                            style: GoogleFonts.ibmPlexSans(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const Icon(Icons.compare_arrows,
                              color: Color(0xFF1A2E4F)),
                        ],
                      ),
                      const SizedBox(height: 16),
                      comparison(
                        victory: victory,
                        defeat: defeat,
                        matchDetails: matchDetails,
                        nickname: nickname,
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  icon: const Icon(Icons.arrow_back),
                  label: const Text('이전 화면으로 돌아가기'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class comparison extends StatefulWidget {
  final List<String> victory; // matchid
  final List<String> defeat; // matchid
  final Map<String, String> matchDetails; // match_id, details
  final String nickname;

  const comparison({
    super.key,
    required this.victory,
    required this.defeat,
    required this.matchDetails,
    required this.nickname,
  });
  @override
  _comparison createState() => _comparison();
}

class _comparison extends State<comparison> {
  bool showGraph = false;
  Map<String, double> victoryRates = {};
  Map<String, double> defeatRates = {};
  List<Map<String, dynamic>> comparisonData = [];
  int vic = 0;
  int def = 0;

  List<Map<String, dynamic>> compare(
      Map<String, double> victoryRates, Map<String, double> defeatRates) {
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
  Widget build(BuildContext context) {
    return Column(
      children: [
        ElevatedButton(
          onPressed: () {
            setState(() {
              vic = getResult();
              def = victory.length - vic;
              victoryRates = cal(widget.matchDetails, widget.victory,
                  widget.nickname); // 이건 문제가 없음
              defeatRates = cal(widget.matchDetails, widget.defeat,
                  widget.nickname); // 이게 문제가 남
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
                          Expanded(
                              flex: 3,
                              child: Text('스탯 이름',
                                  textAlign: TextAlign.center,
                                  style: headerTextStyle)),
                          Expanded(
                              flex: 2,
                              child: Text('승',
                                  textAlign: TextAlign.center,
                                  style: headerTextStyle)),
                          Expanded(
                              flex: 2,
                              child: Text('패',
                                  textAlign: TextAlign.center,
                                  style: headerTextStyle)),
                          Expanded(
                              flex: 2,
                              child: Text('차이',
                                  textAlign: TextAlign.center,
                                  style: headerTextStyle)),
                        ],
                      ),
                    );
                  }

                  Widget buildStatRow(Map<String, dynamic> entry) {
                    return Container(
                      padding:
                          EdgeInsets.symmetric(vertical: 10.0, horizontal: 8.0),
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
                          Expanded(
                              flex: 3,
                              child: Text(entry['key'],
                                  textAlign: TextAlign.center,
                                  style: contentTextStyle)),
                          Expanded(
                              flex: 2,
                              child: Text(entry['victory'].toStringAsFixed(1),
                                  textAlign: TextAlign.center,
                                  style: contentTextStyle)),
                          Expanded(
                              flex: 2,
                              child: Text(entry['defeat'].toStringAsFixed(1),
                                  textAlign: TextAlign.center,
                                  style: contentTextStyle)),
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
                                children: comparisonData
                                    .map<Widget>(buildStatRow)
                                    .toList(),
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
                          style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.blue.shade700),
                        ),
                      ),
                    ],
                  );
                },
              );
            });
          },
          child: Text('스탯 확인'),
        ),
      ],
    );
  }

  int getResult() {
    int a = 0;
    for (int i = 0; i < widget.victory.length; i++) {
      String? d = widget.matchDetails[widget.victory[i]];
      final matchInfo = json.decode(d as String);

      if (matchInfo['nickname'] == widget.nickname) {
        a++;
      }
    }
    return a;
  }
}

Map<String, double> cal(Map<String, String> matchDetails,
    List<String> resultList, String nickname) {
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
    "shootTotal",
    "effectiveShootTotal",
    "shootOutScore",
    "goalTotal",
    "goalTotalDisplay",
    "ownGoal",
    "shootHeading",
    "shootFreekick",
    "goalFreekick",
    "shootInPenalty",
    "goalInPenalty",
    "shootOutPenalty",
    "goalOutPenalty",
    "shootPenaltyKick",
    "goalPenaltyKick"
  ];
// 패스 관련 데이터
  List<String> passData = [
    "passTry",
    "passSuccess",
    "shortPassTry",
    "shortPassSuccess",
    "longPassTry",
    "longPassSuccess",
    "bouncingLobPassTry",
    "bouncingLobPassSuccess",
    "drivenGroundPassTry",
    "drivenGroundPassSuccess",
    "throughPassTry",
    "throughPassSuccess",
    "lobbedThroughPassTry",
    "lobbedThroughPassSuccess"
  ];

// 수비 관련 데이터
  List<String> defenceData = [
    "blockTry",
    "blockSuccess",
    "tackleTry",
    "tackleSuccess"
  ];

// matchDetail 데이터
  List<String> etcData = ["dribble", "possession"];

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
  for (int i = 0; i < resultList.length; i++) {
    String? d = matchDetails[resultList[i]];
    final matchInfo = json.decode(d as String);

    if (matchInfo['nickname'] != nickname) {
      continue;
    }
    var matchDetail = matchInfo['matchDetail'];
    final resultString = matchDetail['matchResult'];
    if (resultString == '승`') {
      matchDetail['matchResult'] = 100;
    } else
      matchDetail['matchResult'] = 0;

    // 카운트 증가
    for (int i = 0; i < counts.length; i++) {
      counts[countData[i]] = (counts[countData[i]] ?? 0) + 1;
    }

    // -------- shoot ---------
    Map<String, dynamic> text3 = matchInfo['shoot'];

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

    counting(counts, shootDataValue, resultRate, "count_goalConversion",
        "shootTotal", "goalTotal", rateData[1]);
    counting(counts, passDataValue, resultRate, "count_pass", "passTry",
        "passSuccess", rateData[2]);
    counting(counts, passDataValue, resultRate, "count_shortPass",
        "shortPassTry", "shortPassSuccess", rateData[3]);
    counting(counts, passDataValue, resultRate, "count_longPass", "longPassTry",
        "longPassSuccess", rateData[4]);
    counting(counts, passDataValue, resultRate, "count_bouncing",
        "bouncingLobPassTry", "bouncingLobPassSuccess", rateData[5]);
    counting(counts, passDataValue, resultRate, "count_driven",
        "drivenGroundPassTry", "drivenGroundPassSuccess", rateData[6]);
    counting(counts, passDataValue, resultRate, "count_through",
        "throughPassTry", "throughPassSuccess", rateData[7]);
    counting(counts, passDataValue, resultRate, "count_lobbedThrough",
        "lobbedThroughPassTry", "lobbedThroughPassSuccess", rateData[8]);
    counting(counts, defenceDataValue, resultRate, "count_block", "blockTry",
        "blockSuccess", rateData[9]);
    counting(counts, defenceDataValue, resultRate, "count_tackle", "tackleTry",
        "tackleSuccess", rateData[10]);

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
    resultRate[rateData[i]] =
        (resultRate[rateData[i]]!.isNaN ? 0 : resultRate[rateData[i]])!;
  }

  return resultRate;
}
