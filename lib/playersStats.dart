import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_fconline/function.dart';

class PlayersStats extends StatelessWidget {
  final String nickname;
  final Map<String, String> matchDetails; // match_id, details
  final Map<String, List<String>> several_match_ids; // nickname, match_ids
  final Map<String, String>
      time_opponent_data; //  match_id, time opponent result
  final double font_size;
  const PlayersStats({
    super.key,
    required this.nickname,
    required this.several_match_ids,
    required this.matchDetails,
    required this.time_opponent_data,
    this.font_size = 20,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('FC Online Data Center')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.all(16), // 내부 여백
              child: Column(
                mainAxisSize: MainAxisSize.min, // 자식 크기에 맞게 Column 높이 설정
                children: [
                  //SizedBox(height: 20),
                  playerStats(
                    nickname: nickname,
                    matchDetails: matchDetails,
                    several_match_ids: several_match_ids,
                    time_opponent_data: time_opponent_data,
                  ),
                ],
              ),
            ),

            SizedBox(
              height: 10,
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

class playerStats extends StatefulWidget {
  final String nickname;
  final Map<String, String> matchDetails; // match_id, details
  final Map<String, List<String>> several_match_ids; // nickname, match_ids
  final Map<String, String>
      time_opponent_data; // match_id, time opponent result

  const playerStats({
    super.key,
    required this.nickname,
    required this.matchDetails,
    required this.several_match_ids,
    required this.time_opponent_data,
  }); // 생성자로 값 전달

  @override
  _playerStats createState() => _playerStats();
}

class _playerStats extends State<playerStats> {
  String detail = '';
  List<String> matchids = [];
  String name = "";
  String position = "";
  Map<String, String> player_position = {}; // player, position
  Map<String, String> position_player = {}; // position, player

  Map<String, Map<String, double>> playerData = {};
  String choice = "";
  Map<String, String> my_time_opponent_data =
      {}; // time opponent result, match_id
  bool sign = false;

  Map<String, int> goalPlayer = {}; // player, goal
  Map<String, int> assistPlayer = {}; // player, goal
  Map<String, dynamic>? _selectedMatch;
  Map<String, dynamic>? _selectedOpponentMatch;

  String? _normalizePosition(String rawPos) {
    final pos = rawPos.trim();
    final upper = pos.toUpperCase();
    const allowed = {
      'GK',
      'SW',
      'RB',
      'LB',
      'RCB',
      'LCB',
      'CB',
      'RWB',
      'LWB',
      'RDM',
      'LDM',
      'CDM',
      'RM',
      'LM',
      'RCM',
      'LCM',
      'CM',
      'RAM',
      'LAM',
      'CAM',
      'RW',
      'LW',
      'RF',
      'LF',
      'CF',
      'RS',
      'LS',
      'ST',
      'SUB'
    };
    if (allowed.contains(upper)) return upper;

    if (pos.contains('골키퍼')) return 'GK';
    if (pos.contains('스위퍼')) return 'SW';
    if (pos.contains('윙백')) {
      if (pos.contains('좌') || pos.contains('L')) return 'LWB';
      if (pos.contains('우') || pos.contains('R')) return 'RWB';
      return 'LWB';
    }
    if (pos.contains('풀백') ||
        pos.contains('라이트백') ||
        pos.contains('레프트백') ||
        pos.contains('측면 수비')) {
      if (pos.contains('좌') || pos.contains('L')) return 'LB';
      if (pos.contains('우') || pos.contains('R')) return 'RB';
      return 'LB';
    }
    if (pos.contains('센터백') || (pos.contains('중앙') && pos.contains('수비')))
      return 'CB';
    if (pos.contains('수비형') && pos.contains('미드')) return 'CDM';
    if (pos.contains('공격형') && pos.contains('미드')) return 'CAM';
    if (pos.contains('중앙') && pos.contains('미드')) return 'CM';
    if (pos.contains('미드')) {
      if (pos.contains('좌') || pos.contains('L')) return 'LM';
      if (pos.contains('우') || pos.contains('R')) return 'RM';
      return 'CM';
    }
    if (pos.contains('윙어')) {
      if (pos.contains('좌') || pos.contains('L')) return 'LW';
      if (pos.contains('우') || pos.contains('R')) return 'RW';
      return 'LW';
    }
    if (pos.contains('세컨드') || pos.contains('포워드')) return 'CF';
    if (pos.contains('스트라이커')) return 'ST';

    return null;
  }

  @override
  void initState() {
    super.initState();
    matchids = widget.several_match_ids[widget.nickname]!;
    MyData();
  }

  void MyData() {
    setState(() {
      for (String id in matchids) {
        my_time_opponent_data[widget.time_opponent_data[id]!] = id;
      }
    });
  }

  void Dictionary(var matchInfo) async {
    playerData.clear();
    player_position.clear();
    position_player.clear();

    var players = matchInfo['player'];

    double sum = 0;

    for (int i = 0; i < 18; i++) {
      final player = players[i];
      final spid = player['spId'];
      name = playerNameDictionary[spid]!;
      final po = player['spPosition'];
      final rawPos = playerPositionDictionary[po] ?? '';
      final normalized = _normalizePosition(rawPos);
      final pos = normalized ?? rawPos;

      print(player['status']['dribble']);
      sum += player['status']['dribble'];

      setState(() {
        if (pos != 'SUB' && pos.isNotEmpty) {
          player_position[name] = pos;
          position_player[pos] = name;
          playerData.putIfAbsent(
              name, () => processPlayerStats(player['status']));
          goalPlayer[name] = player['status']['goal'];
          assistPlayer[name] = player['status']['assist'];
        }
      });
    }

    print(sum / 18);
  }

  TeamData _buildTeamData(Map<String, dynamic> matchInfo) {
    final Map<String, String> localPlayerPosition = {};
    final Map<String, String> localPositionPlayer = {};
    final Map<String, Map<String, double>> localPlayerData = {};
    final Map<String, int> localGoalPlayer = {};
    final Map<String, int> localAssistPlayer = {};

    final players = matchInfo['player'];
    for (int i = 0; i < 18; i++) {
      final player = players[i];
      final spid = player['spId'];
      final playerName = playerNameDictionary[spid]!;
      final po = player['spPosition'];
      final rawPos = playerPositionDictionary[po] ?? '';
      final normalized = _normalizePosition(rawPos);
      final pos = normalized ?? rawPos;

      if (pos != 'SUB' && pos.isNotEmpty) {
        localPlayerPosition[playerName] = pos;
        localPositionPlayer[pos] = playerName;
        localPlayerData.putIfAbsent(
            playerName, () => processPlayerStats(player['status']));
        localGoalPlayer[playerName] = player['status']['goal'];
        localAssistPlayer[playerName] = player['status']['assist'];
      }
    }

    return TeamData(
      playerPosition: localPlayerPosition,
      positionPlayer: localPositionPlayer,
      playerData: localPlayerData,
      goals: localGoalPlayer,
      assists: localAssistPlayer,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      Row(
        mainAxisAlignment: MainAxisAlignment.center, // Spinner 가운데 정렬
        children: [
          Spinner(
            items: my_time_opponent_data.keys.toList(),
            onChanged: (value) {
              choice = value;
              final baseId = my_time_opponent_data[choice]!;
              final opponentId = baseId.endsWith('0')
                  ? '${baseId.substring(0, baseId.length - 1)}1'
                  : '${baseId.substring(0, baseId.length - 1)}0';
              String? details = widget.matchDetails[baseId];
              String? detailsOpponent = widget.matchDetails[opponentId];
              var matchInfo = json.decode(details as String);
              var matchInfoOpponent = json.decode(detailsOpponent as String);
              setState(() {
                playerData = {};
                Dictionary(matchInfo);
                _selectedMatch = matchInfo;
                _selectedOpponentMatch = matchInfoOpponent;
              });
            },
            maxTextLength: 100,
            width: MediaQuery.of(context).size.width - 75,
          ),
        ],
      ),
      if (_selectedMatch != null && _selectedOpponentMatch != null) ...[
        SizedBox(height: 16),
        _buildInlinePitch(
          _buildTeamData(_selectedMatch!),
          _buildTeamData(_selectedOpponentMatch!),
        ),
      ],
    ]);
  }

  Widget _buildInlinePitch(TeamData homeTeam, TeamData awayTeam) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.72,
      padding: EdgeInsets.fromLTRB(12, 0, 12, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0xFF0E3B1F),
                    Color(0xFF0A2E16),
                  ],
                ),
                border: Border.all(
                  color: Color(0xFF1F6B35),
                  width: 2,
                ),
                borderRadius: BorderRadius.circular(8),
              ),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final double stPosX = constraints.maxWidth * 0.425;
                  final double intervalX = constraints.maxWidth * 0.20;
                  final double halfHeight = constraints.maxHeight / 2;

                  List<PositionButton> buildPositions(double yOffset,
                      {required bool invert}) {
                    final double insetTop = halfHeight * 0.05;
                    final double insetBottom = halfHeight * 0.14;
                    final double usable = halfHeight - insetTop - insetBottom;

                    double yFromFactor(double f) {
                      final factor = invert ? (1.0 - f) : f;
                      return yOffset + insetTop + usable * factor;
                    }

                    // Keep attacking/midfield rows locked to fixed lines.
                    // Badge + button is treated as one visual unit, so rows use wider spacing.
                    const row1 = 0.02; // ST, LW, RW
                    const row2 = 0.16; // RF, CF, LF
                    const row3 = 0.30; // LAM, CAM, RAM
                    const row4 = 0.44; // RM, CM, LM
                    const row5 = 0.58; // RDM, CDM, LDM

                    return [
                      PositionButton(
                          'RS', yFromFactor(row1), stPosX + intervalX * 0.6),
                      PositionButton(
                          'LS', yFromFactor(row1), stPosX - intervalX * 0.6),
                      PositionButton('ST', yFromFactor(row1), stPosX),
                      PositionButton(
                          'RW', yFromFactor(row1), stPosX + intervalX * 1.2),
                      PositionButton(
                          'LW', yFromFactor(row1), stPosX - intervalX * 1.2),
                      PositionButton(
                          'RF', yFromFactor(row2), stPosX + intervalX * 0.6),
                      PositionButton(
                          'LF', yFromFactor(row2), stPosX - intervalX * 0.6),
                      PositionButton('CF', yFromFactor(row2), stPosX),
                      PositionButton(
                          'RAM', yFromFactor(row3), stPosX + intervalX * 0.6),
                      PositionButton(
                          'LAM', yFromFactor(row3), stPosX - intervalX * 0.6),
                      PositionButton('CAM', yFromFactor(row3), stPosX),
                      PositionButton(
                          'RM', yFromFactor(row4), stPosX + intervalX * 1.2),
                      PositionButton(
                          'LM', yFromFactor(row4), stPosX - intervalX * 1.2),
                      PositionButton(
                          'RCM', yFromFactor(row4), stPosX + intervalX * 0.6),
                      PositionButton(
                          'LCM', yFromFactor(row4), stPosX - intervalX * 0.6),
                      PositionButton('CM', yFromFactor(row4), stPosX),
                      PositionButton(
                          'RDM', yFromFactor(row5), stPosX + intervalX * 0.6),
                      PositionButton(
                          'LDM', yFromFactor(row5), stPosX - intervalX * 0.6),
                      PositionButton('CDM', yFromFactor(row5), stPosX),
                      PositionButton('SW', yFromFactor(0.68), stPosX),
                      PositionButton(
                          'RWB', yFromFactor(0.68), stPosX + intervalX * 1.3),
                      PositionButton(
                          'LWB', yFromFactor(0.68), stPosX - intervalX * 1.3),
                      PositionButton(
                          'RB', yFromFactor(0.80), stPosX + intervalX * 1.3),
                      PositionButton(
                          'LB', yFromFactor(0.80), stPosX - intervalX * 1.3),
                      PositionButton(
                          'RCB', yFromFactor(0.80), stPosX + intervalX * 0.7),
                      PositionButton(
                          'LCB', yFromFactor(0.80), stPosX - intervalX * 0.7),
                      PositionButton('CB', yFromFactor(0.80), stPosX),
                      PositionButton('GK', yFromFactor(0.92), stPosX),
                    ];
                  }

                  final fieldLineColor =
                      const Color(0xFF2C8A46).withValues(alpha: 0.6);
                  final homePositions =
                      buildPositions(-halfHeight * 0.06, invert: true);
                  final awayPositions =
                      buildPositions(halfHeight, invert: false);

                  return Stack(
                    children: [
                      Positioned.fill(
                        child: CustomPaint(
                          painter: _PitchPainter(fieldLineColor),
                        ),
                      ),
                      ...homePositions
                          .where((pos) =>
                              homeTeam.positionPlayer.containsKey(pos.position))
                          .map((pos) =>
                              buildPositionedLocal(context, pos, homeTeam))
                          .toList(),
                      ...awayPositions
                          .where((pos) =>
                              awayTeam.positionPlayer.containsKey(pos.position))
                          .map((pos) =>
                              buildPositionedLocal(context, pos, awayTeam))
                          .toList(),
                    ],
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildPositioned(BuildContext context, PositionButton pos) {
    double circle_size = 30;
    final playerName = position_player[pos.position];
    final goals = goalPlayer[playerName] ?? 0;
    final assists = assistPlayer[playerName] ?? 0;
    return Positioned(
      top: pos.top,
      left: pos.left,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              shape: CircleBorder(),
              padding: EdgeInsets.all(8),
              minimumSize: Size(circle_size, circle_size),
              // 포지션에 따라 버튼 색상을 다르게 설정할 수도 있습니다
              backgroundColor: getPositionColor(pos.position),
            ),
            onPressed: () => onPositionPressed(
                context, pos.position, position_player, playerData),
            child: Text(
              pos.position.length > 3
                  ? pos.position.substring(0, 3)
                  : pos.position,
              style: TextStyle(fontSize: circle_size / 3, color: Colors.white),
            ),
          ),
          if (goals > 0 || assists > 0)
            Positioned(
              top: 2,
              right: 2,
              child: _buildCompactContributionBadge(
                  goals: goals, assists: assists),
            ),
        ],
      ),
    );
  }

  Widget buildPositionedLocal(
      BuildContext context, PositionButton pos, TeamData teamData) {
    double circle_size = 26;
    final playerName = teamData.positionPlayer[pos.position];
    final goals = teamData.goals[playerName] ?? 0;
    final assists = teamData.assists[playerName] ?? 0;
    return Positioned(
      top: pos.top,
      left: pos.left,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              shape: CircleBorder(),
              padding: EdgeInsets.all(6),
              minimumSize: Size(circle_size, circle_size),
              backgroundColor: getPositionColor(pos.position),
            ),
            onPressed: () => showStats(context,
                teamData.positionPlayer[pos.position]!, teamData.playerData),
            child: Text(
              pos.position.length > 3
                  ? pos.position.substring(0, 3)
                  : pos.position,
              style: TextStyle(fontSize: circle_size / 3, color: Colors.white),
            ),
          ),
          if (goals > 0 || assists > 0)
            Positioned(
              top: 2,
              right: 2,
              child: _buildCompactContributionBadge(
                  goals: goals, assists: assists),
            ),
        ],
      ),
    );
  }

  Widget _buildCompactContributionBadge(
      {required int goals, required int assists}) {
    final String label;
    if (goals > 0 && assists > 0) {
      label = 'G$goals A$assists';
    } else if (goals > 0) {
      label = 'G$goals';
    } else {
      label = 'A$assists';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 1),
      decoration: BoxDecoration(
        color: Colors.black87,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 7,
          color: Colors.white,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class TeamData {
  final Map<String, String> playerPosition;
  final Map<String, String> positionPlayer;
  final Map<String, Map<String, double>> playerData;
  final Map<String, int> goals;
  final Map<String, int> assists;

  TeamData({
    required this.playerPosition,
    required this.positionPlayer,
    required this.playerData,
    required this.goals,
    required this.assists,
  });
}

class _PitchPainter extends CustomPainter {
  final Color lineColor;

  _PitchPainter(this.lineColor);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = lineColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    final rect = Rect.fromLTWH(6, 6, size.width - 12, size.height - 12);
    canvas.drawRect(rect, paint);

    // Halfway line
    canvas.drawLine(
      Offset(6, size.height / 2),
      Offset(size.width - 6, size.height / 2),
      paint,
    );

    // Center circle
    canvas.drawCircle(
        Offset(size.width / 2, size.height / 2), size.width * 0.12, paint);

    // Penalty boxes (top and bottom)
    final boxWidth = size.width * 0.45;
    final boxHeight = size.height * 0.18;
    final boxLeft = (size.width - boxWidth) / 2;
    canvas.drawRect(Rect.fromLTWH(boxLeft, 6, boxWidth, boxHeight), paint);
    canvas.drawRect(
        Rect.fromLTWH(
            boxLeft, size.height - 6 - boxHeight, boxWidth, boxHeight),
        paint);

    // Goal boxes
    final goalBoxWidth = size.width * 0.25;
    final goalBoxHeight = size.height * 0.08;
    final goalBoxLeft = (size.width - goalBoxWidth) / 2;
    canvas.drawRect(
        Rect.fromLTWH(goalBoxLeft, 6, goalBoxWidth, goalBoxHeight), paint);
    canvas.drawRect(
        Rect.fromLTWH(goalBoxLeft, size.height - 6 - goalBoxHeight,
            goalBoxWidth, goalBoxHeight),
        paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class PositionButton {
  final String position;
  final double top;
  final double left;

  PositionButton(this.position, this.top, this.left);
}

// 포지션 표시 여부를 결정하는 함수
bool shouldShowPosition(String position, Map<String, String> player_position) {
  return player_position.containsValue(position);
}

// 선택적: 포지션별 색상 지정
Color getPositionColor(String position) {
  // 포지션별로 다른 색상을 반환할 수 있습니다
  if (position == 'GK') return Colors.yellow;
  if (position.contains('B') || position.contains('SW')) return Colors.blue;
  if (position.contains('M')) return Colors.green;
  if (position.contains('W') ||
      position.contains('F') ||
      position.contains('S')) return Colors.red;
  return Colors.grey;
}

// 버튼 클릭 이벤트 처리
void onPositionPressed(
    BuildContext context,
    String containsValue,
    Map<String, String> position_player,
    Map<String, Map<String, double>> playerData) {
  print('$containsValue 버튼이 클릭되었습니다');
  showStats(context, position_player[containsValue]!, playerData);
}

//팝업창 - 스탯
void showStats(BuildContext context, String playerName,
    Map<String, Map<String, double>> playerData) {
  Map<String, double>? comparison = playerData[playerName];

  showDialog(
    context: context,
    builder: (BuildContext context) {
      return AlertDialog(
        title: Text(
          playerName,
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
                  padding:
                      EdgeInsets.symmetric(vertical: 10.0, horizontal: 8.0),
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

// 나중에 포지션 별 중요 스탯만 나오게 해보자
Map<String, double> processPlayerStats(Map<String, dynamic> rawStats) {
  Map<String, double> processedStats = {};

  // _JsonMap의 값들을 double로 변환하여 계산
  double getDoubleValue(dynamic value) {
    if (value is int) {
      return value.toDouble();
    }
    return value as double;
  }

  double calculateSuccessRate(double success, double total) {
    return total == 0 ? 0.0 : (success / total) * 100;
  }

  // 통계 계산 로직
  processedStats['골'] = getDoubleValue(rawStats['goal']);
  processedStats['어시스트'] = getDoubleValue(rawStats['assist']);
  processedStats['슛 수'] = getDoubleValue(rawStats['shoot']);

  processedStats['슈팅 성공률'] = calculateSuccessRate(
    getDoubleValue(rawStats['effectiveShoot']),
    getDoubleValue(rawStats['shoot']),
  );

  processedStats['드리블 성공률'] = calculateSuccessRate(
    getDoubleValue(rawStats['dribbleSuccess']),
    getDoubleValue(rawStats['dribbleTry']),
  );

  processedStats['패스 성공률'] = calculateSuccessRate(
    getDoubleValue(rawStats['passSuccess']),
    getDoubleValue(rawStats['passTry']),
  );

  processedStats['공중볼 성공률'] = calculateSuccessRate(
    getDoubleValue(rawStats['aerialSuccess']),
    getDoubleValue(rawStats['aerialTry']),
  );

  processedStats['태클 성공률'] = calculateSuccessRate(
    getDoubleValue(rawStats['tackle']),
    getDoubleValue(rawStats['tackleTry']),
  );

  processedStats['볼 소유 성공률'] = calculateSuccessRate(
    getDoubleValue(rawStats['ballPossesionSuccess']),
    getDoubleValue(rawStats['ballPossesionTry']),
  );

  processedStats['블록 성공률'] = calculateSuccessRate(
    getDoubleValue(rawStats['block']),
    getDoubleValue(rawStats['blockTry']),
  );

  processedStats['드리블 거리'] = getDoubleValue(rawStats['dribble']);

  processedStats['가로채기'] = getDoubleValue(rawStats['intercept']);

  processedStats['디펜딩 수'] = getDoubleValue(rawStats['defending']);

  processedStats['선수 평점'] = getDoubleValue(rawStats['spRating']);

  return processedStats;
}
