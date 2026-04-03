import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_fconline/function.dart';
import 'package:flutter_fconline/analytics_widgets.dart';
import 'package:google_fonts/google_fonts.dart';

class Statsofmatches extends StatelessWidget {
  final String nickname;
  final Map<String, String> matchDetails; // match_id, details
  final Map<String, List<String>> several_match_ids; // nickname, match_ids
  final double font_size;

  const Statsofmatches({
    super.key,
    required this.nickname,
    required this.several_match_ids,
    required this.matchDetails,
    this.font_size = 20,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('FC Online Data Center')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(0, 12, 0, 24),
          child: StaggeredColumn(
            children: [
              Card(
                margin: const EdgeInsets.symmetric(horizontal: 0),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "선수 평균 스탯",
                            style: GoogleFonts.ibmPlexSans(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const Icon(Icons.query_stats,
                              color: Color(0xFF1A2E4F)),
                        ],
                      ),
                      const SizedBox(height: 16),
                      statsofmatches(
                        nickname: nickname,
                        matchDetails: matchDetails,
                        several_match_ids: several_match_ids,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 0),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    icon: const Icon(Icons.arrow_back),
                    label: const Text('이전 화면으로 돌아가기'),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class statsofmatches extends StatefulWidget {
  final String nickname;
  final Map<String, String> matchDetails; // match_id, details
  final Map<String, List<String>> several_match_ids; // nickname, match_ids

  const statsofmatches({
    super.key,
    required this.nickname,
    required this.matchDetails,
    required this.several_match_ids,
  }); // 생성자로 값 전달

  @override
  _statsofmatches createState() => _statsofmatches();
}

class _statsofmatches extends State<statsofmatches> {
  List<String> matchids = [];
  String name = "";
  Map<String, double>? previousStats = {};
  String choice = '';
  Set<String> playerName = {};
  Map<String, Map<String, double>> playerData = {};
  Map<String, String> nameToPosition = {};
  String? selectedPlayer;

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
      final pos = playerPositionDictionary[po]!;
      nameToPosition.putIfAbsent(name, () => pos);
      setState(() {
        playerData.update(
          name,
          (existingStats) =>
              processPlayerStats(player['status'], existingStats),
          ifAbsent: () => processPlayerStats(player['status'], null),
        );
        playerName.add(name);
      });
    }
    setState(() {
      choice = playerName.first;
      selectedPlayer = choice;
    });
  }

  @override
  Widget build(BuildContext context) {
    // 플레이어 이름을 '평균 평점' 기준으로 내림차순 정렬
    List<String> sortedPlayerNames = playerName.toList()
      ..sort((a, b) => (playerData[b]?['평균 평점'] ?? 0)
          .compareTo(playerData[a]?['평균 평점'] ?? 0));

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
                selectedPlayer = value;
              });
              print('Selected value: $value');
            },
            maxTextLength: 50,
            width: 150,
          ),
        SizedBox(height: 16),
        if (selectedPlayer != null && playerData[selectedPlayer!] != null) ...[
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFD6DAE1)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "${nameToPosition[selectedPlayer!] ?? '-'}  $selectedPlayer",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 10),
                ...playerData[selectedPlayer!]!.entries.map((entry) {
                  return Container(
                    padding:
                        EdgeInsets.symmetric(vertical: 8.0, horizontal: 4.0),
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
                              horizontal: 10.0, vertical: 4.0),
                          decoration: BoxDecoration(
                            color: Colors.blue.shade50,
                            borderRadius: BorderRadius.circular(10),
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
              ],
            ),
          ),
        ],
      ],
    );
  }
}

Map<String, double> processPlayerStats(
  Map<String, dynamic> rawStats,
  Map<String, double>? previousStats,
) {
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
  double calculateAverage(
      double previousAverage, double currentValue, double games) {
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
    '슛 수': 'shoot',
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
