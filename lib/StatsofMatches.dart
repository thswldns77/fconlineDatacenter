import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_fconline/function.dart';

class Statsofmatches extends StatelessWidget {

  String nickname = '';
  Map<String, String> matchDetails = {}; // match_id, details
  Map<String, List<String>> several_match_ids= {}; // nickname, match_ids
  double font_size = 20;

  Statsofmatches({required this.nickname, required this.several_match_ids, required this.matchDetails});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          title: Text('FC Online Data Center')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            SizedBox(height: 50,),
            SizedBox(height: MediaQuery.of(context).size.height / 4),
            FullWidthBannerAd(
              bannerAd: AdManager.instance.StatsofMatchesAd,

            ),
            SizedBox(height: 10,),
            Card(
              elevation: 4, // 그림자 높이
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12), // 카드 모서리 둥글게
              ),
              margin: EdgeInsets.all(16), // 외부 여백
              child: Padding(
                padding: EdgeInsets.all(16), // 내부 여백
                child: Column(
                  mainAxisSize: MainAxisSize.min, // 자식 크기에 맞게 Column 높이 설정
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        Text('$nickname', style: TextStyle(fontSize: font_size)),
                      ],
                    ),
                    SizedBox(height: 20),
                    statsofmatches(nickname: nickname, matchDetails: matchDetails, several_match_ids: several_match_ids),

                  ],
                ),
              ),
            ),
            SizedBox(height: 10,),
            FullWidthBannerAd(
                bannerAd: AdManager.instance.StatsofMatchesBAd,
            ),
            Spacer(), // 이 Spacer가 위젯 사이의 남은 공간을 차지합니다.

            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: Text('이전 화면으로 돌아가기'),
            ),

            SizedBox(height: 20),
          ],

        ),

      ),
    );
  }
}


class statsofmatches extends StatefulWidget {
  final String nickname;
  Map<String, String> matchDetails; // match_id, details
  Map<String, List<String>> several_match_ids; // nickname, match_ids

  statsofmatches({required this.nickname, required this.matchDetails, required this.several_match_ids}); // 생성자로 값 전달

  @override
  _statsofmatches createState() =>  _statsofmatches();
}
class _statsofmatches extends State<statsofmatches> {
  List<String> matchids = [];
  String name ="";
  Map<String, double>? previousStats = {};
  String choice = '';
  Set<String> playerName = {};
  Map<String, Map<String, double>> playerData = {};
  Map<String, String> nameToPosition = {};

  @override
  void initState() {
    super.initState();
    matchids = widget.several_match_ids[widget.nickname]!;
    g(matchids);
  }


  void g(List<String> matchids) {
    for (String m in matchids) {
      String? details = widget.matchDetails[m];
      final matchInfo = json.decode(details as String);
      Calculate(matchInfo);
    }


  }

  Future<void> Calculate(final matchInfo) async {

    var players = matchInfo['player'];

    for (int i = 0; i < 18; i++) {
      final player = players[i];
      final spid = player['spId'];
      name = playerNameDictionary[spid]!;
      final po = player['spPosition'];
      final pos =  playerPositionDictionary[po]!;
      nameToPosition.putIfAbsent(name, () => pos);
      setState(() {
        playerData.update(
          name,
              (existingStats) => processPlayerStats(player['status'], existingStats),
          ifAbsent: () => processPlayerStats(player['status'], null),
        );
        playerName.add(name);

      });
    }
    setState(() {
      choice = playerName.first;
    });

  }

  // 버튼 클릭 이벤트 처리
  void onPositionPressed(BuildContext context, String name, Map<String, Map<String, double>> playerData) {
    print('$name 버튼이 클릭되었습니다');

    showStats(context, name, playerData);
  }

//팝업창 - 스탯
  void showStats(BuildContext context, String playerName, Map<String, Map<String, double>> playerData) {

    Map<String, double>? comparison = playerData[playerName];

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            nameToPosition[playerName]! +"  "+ playerName ,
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
  @override
  Widget build(BuildContext context) {
    // 플레이어 이름을 '평균 평점' 기준으로 내림차순 정렬
    List<String> sortedPlayerNames = playerName.toList()
      ..sort((a, b) => (playerData[b]?['평균 평점'] ?? 0).compareTo(playerData[a]?['평균 평점'] ?? 0));

    return Column(
      children: [
        if (sortedPlayerNames.isEmpty)
          Text('선수 데이터가 없습니다') // 데이터 없음 표시
        else
          Spinner(
            items: sortedPlayerNames, // 정렬된 리스트 사용
            onChanged: (value) {
              setState(() {
                choice = value;
              });
              print('Selected value: $value');
            },
            maxTextLength: 50,
            width: 150,
          ),
        SizedBox(height: 20),
        ElevatedButton(
          onPressed: sortedPlayerNames.isEmpty
              ? null // 버튼 비활성화
              : () => onPositionPressed(context, choice, playerData),
          child: Text('스탯 확인'),
        ),
      ],
    );
  }

}

Map<String, double> processPlayerStats(Map<String, dynamic> rawStats, Map<String, double>? previousStats,) {
  Map<String, double> processedStats = {};

  // 상수로 키 정의
  const String gamesKey = '경기 수';

  // Helper function: 숫자 변환
  double getDoubleValue(dynamic value) {
    if (value is int) return value.toDouble();
    return value is double ? value : 0.0;
  }

  // Helper function: 이전 값 가져오기 (없으면 0)
  double getPreviousValue(String key) {
    return previousStats?[key] ?? 0.0;
  }

  // Helper function: 평균 계산
  double calculateAverage(double previousAverage, double currentValue, double games) {
    return (previousAverage * (games - 1) + currentValue) / games;
  }

  // Helper function: 성공률 계산
  double calculateSuccessRate(double success, double total) {
    return total == 0 ? 0.0 : (success / total) * 100;
  }

  // 경기 수 계산
  double games = getPreviousValue(gamesKey) + 1;
  processedStats[gamesKey] = games;

  // 성공률 계산 항목
  Map<String, List<String>> successRateData = {
    '슈팅 성공률': ['effectiveShoot', 'shoot'],
    '드리블 성공률': ['dribbleSuccess', 'dribbleTry'],
    '패스 성공률': ['passSuccess', 'passTry'],
    '공중볼 성공률': ['aerialSuccess', 'aerialTry'],
    '태클 성공률': ['tackle', 'tackleTry'],
    '블록 성공률': ['block', 'blockTry'],
  };

  successRateData.forEach((key, fields) {
    double success = getDoubleValue(rawStats[fields[0]]);
    double total = getDoubleValue(rawStats[fields[1]]);
    double currentRate = calculateSuccessRate(success, total);
    double previousRate = getPreviousValue(key);
    processedStats[key] = calculateAverage(previousRate, currentRate, games);
  });

  // 누적 통계 평균 계산
  Map<String, String> cumulativeStatsData = {
    '슛 수' : 'shoot',
    '골': 'goal',
    '어시스트': 'assist',
    '드리블 거리': 'dribble',
    '가로채기': 'intercept',
    '디펜딩 수': 'defending',
    '옐로카드': 'yellowCards',
    '레드카드': 'redCards',
    '평균 평점': 'spRating',
  };

  cumulativeStatsData.forEach((key, field) {
    double currentValue = getDoubleValue(rawStats[field]);
    //if (key == '드리블 거리') currentValue /= 10; // 드리블 거리는 10으로 나눔
    double previousValue = getPreviousValue(key);
    processedStats[key] = calculateAverage(previousValue, currentValue, games);
  });

  return processedStats;
}
