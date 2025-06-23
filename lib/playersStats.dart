import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_fconline/function.dart';

class PlayersStats extends StatelessWidget {

  String nickname = '';
  Map<String, String> matchDetails = {}; // match_id, details
  Map<String, List<String>> several_match_ids= {}; // nickname, match_ids
  Map<String, String> time_opponent_data = {}; //  match_id, time opponent result
  double font_size = 20;
  PlayersStats({required this.nickname, required this.several_match_ids, required this.matchDetails, required this.time_opponent_data});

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
            SizedBox(height: MediaQuery.of(context).size.height / 4),
            FullWidthBannerAd(
                bannerAd: AdManager.instance.playersStatsAd,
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
                    playerStats(nickname: nickname, matchDetails: matchDetails, several_match_ids: several_match_ids, time_opponent_data:time_opponent_data, ),

                  ],
                ),
              ),
            ),

            SizedBox(height: 10,),

            FullWidthBannerAd(
                bannerAd: AdManager.instance.playersStatsBAd,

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
  Map<String, String> matchDetails; // match_id, details
  Map<String, List<String>> several_match_ids; // nickname, match_ids
  Map<String, String> time_opponent_data; // match_id, time opponent result

  playerStats({required this.nickname, required this.matchDetails, required this.several_match_ids, required this.time_opponent_data}); // 생성자로 값 전달

  @override
  _playerStats createState() =>  _playerStats();
}

class _playerStats extends State<playerStats> {
  String detail = '';
  List<String> matchids = [];
  String name ="";
  String position = "";
  Map<String, String> player_position = {}; // player, position
  Map<String, String> position_player = {}; // position, player

  Map<String, Map<String, double>> playerData = {};
  String choice = "";
  Map<String, String> my_time_opponent_data = {}; // time opponent result, match_id
  bool sign = false;

  Map<String, int>goalPlayer = {}; // player, goal
  Map<String, int>assistPlayer = {}; // player, goal


  @override
  void initState() {
    super.initState();
    matchids = widget.several_match_ids[widget.nickname]!;
    MyData();
  }

  void MyData(){
    setState(() {
      for(String id in matchids){
        my_time_opponent_data[widget.time_opponent_data[id]!] = id;
      }
    });
  }

  void Dictionary(var matchInfo) async{
    playerData.clear();
    player_position.clear();
    position_player.clear();

    var players = matchInfo['player'];


    double sum = 0;

    for(int i = 0; i < 18; i++){
      final player = players[i];
      final spid = player['spId'];
      name = playerNameDictionary[spid]!;
      final po = player['spPosition'];
      final pos =  playerPositionDictionary[po]!;

      print(player['status']['dribble']);
      sum += player['status']['dribble'];

      setState(() {
        if(pos != 'SUB'){
          player_position[name] = pos;
          position_player[pos] = name;
          playerData.putIfAbsent(name, () => processPlayerStats(player['status']));
          goalPlayer[name] = player['status']['goal'];
          assistPlayer[name] = player['status']['assist'];
        }
      });
    }

    print(sum / 18);
  }

  @override
  Widget build(BuildContext context) {
    final double st_pos_x = (MediaQuery.of(context).size.width * 0.29 ); // Box 기준 X 중심
    print("가로 길이 => $st_pos_x");
    final double st_pos_y = (MediaQuery.of(context).size.height - 250) / 48; // Box 기준 Y 중심
    double interval = 55;

    final List<PositionButton> positions = [
      // 골키퍼
      PositionButton('GK', st_pos_y+interval*6, st_pos_x),

      // 수비수 라인
      PositionButton('RB', st_pos_y+interval*5, st_pos_x+interval*2),
      PositionButton('LB', st_pos_y+interval*5, st_pos_x-interval*2),
      PositionButton('RCB', st_pos_y+interval*5, st_pos_x+interval),
      PositionButton('LCB', st_pos_y+interval*5, st_pos_x-interval),
      PositionButton('CB', st_pos_y+interval*5, st_pos_x),

      // 스위퍼 라인
      PositionButton('SW', st_pos_y+interval*4+interval/2, st_pos_x),
      PositionButton('RWB', st_pos_y+interval*4+interval/2, st_pos_x+interval*2),
      PositionButton('LWB', st_pos_y+interval*4+interval/2, st_pos_x-interval*2),

      // 수비적 미드필더
      PositionButton('RDM', st_pos_y+interval*4, st_pos_x+interval),
      PositionButton('LDM', st_pos_y+interval*4, st_pos_x-interval),
      PositionButton('CDM', st_pos_y+interval*4, st_pos_x),

      // 중앙 미드필더
      PositionButton('RM', st_pos_y+interval*3, st_pos_x+interval*2),
      PositionButton('LM', st_pos_y+interval*3, st_pos_x-interval*2),
      PositionButton('RCM', st_pos_y+interval*3, st_pos_x+interval),
      PositionButton('LCM', st_pos_y+interval*3, st_pos_x-interval),
      PositionButton('CM', st_pos_y+interval*3, st_pos_x),

      // 공격적 미드필더
      PositionButton('RAM', st_pos_y+interval*2, st_pos_x+interval),
      PositionButton('LAM', st_pos_y+interval*2, st_pos_x-interval),
      PositionButton('CAM', st_pos_y+interval*2, st_pos_x),

      // 윙어
      PositionButton('RW', st_pos_y+interval/2, st_pos_x+interval*2),
      PositionButton('LW', st_pos_y+interval/2, st_pos_x-interval*2),

      // 포워드
      PositionButton('RF', st_pos_y+interval, st_pos_x+interval),
      PositionButton('LF', st_pos_y+interval, st_pos_x-interval),
      PositionButton('CF', st_pos_y+interval, st_pos_x),

      // 스트라이커
      PositionButton('RS', st_pos_y, st_pos_x+interval),
      PositionButton('LS', st_pos_y, st_pos_x-interval),
      PositionButton('ST', st_pos_y, st_pos_x),
    ];


    return Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,  // Spinner 가운데 정렬
            children: [
              Spinner(
                items: my_time_opponent_data.keys.toList(),
                onChanged: (value) {
                  choice = value;
                  String? details = widget.matchDetails[my_time_opponent_data[choice]];
                  var matchInfo = json.decode(details as String);
                  setState(() {
                    playerData = {}; // 초기화를 해줘야 선수를 눌렀을 때 경기마다 값을 달리할 수 있음 -> 이게 없으면 어떤 경기든 같은 값을 가지게 됨
                    Dictionary(matchInfo);
                    showDialog(
                      context: context,
                      builder: (BuildContext context) {
                        return AlertDialog(
                          contentPadding: EdgeInsets.zero,  // 내용 패딩 없애기
                          content: Container(
                            height: MediaQuery.of(context).size.height * 0.6,
                            width: MediaQuery.of(context).size.width * 0.8,
                            child: Container(
                              margin: EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: Colors.white,  // 배경색
                                border: Border.all(
                                  color: Colors.green,  // 윤곽선 색상
                                  width: 2,             // 윤곽선 두께
                                ),
                                borderRadius: BorderRadius.circular(8), // 윤곽선 모서리 둥글게 설정
                              ),
                              child: Stack(
                                children: positions
                                    .where((pos) => shouldShowPosition(pos.position, player_position))
                                    .map((pos) => buildPositioned(context, pos))
                                    .toList(),
                              ),
                            ),
                          ),
                          actions: <Widget>[
                            TextButton(
                              onPressed: () {
                                Navigator.of(context).pop();  // 다이얼로그 닫기
                              },
                              child: Text('확인', style: TextStyle(color: Colors.green)),  // 확인 버튼 텍스트
                            ),
                          ],
                        );
                      },
                    );

                  });
                },
                maxTextLength: 100,
                width: MediaQuery.of(context).size.width - 75,
              ),
            ],
          ),
        ],
      );
  }


  Widget buildPositioned(BuildContext context, PositionButton pos) {
    double circle_size = 30;
    return Positioned(
      top: pos.top,
      left: pos.left,
      child: Column(
        children: [
          if(assistPlayer[position_player[pos.position]]! == 0) // 아이콘의 높이가 같게 하기 위해 넣음
            Text(
              ' ',
              style: TextStyle(fontSize: circle_size/3, fontWeight: FontWeight.bold),
            ),
          if(goalPlayer[position_player[pos.position]]! == 0) // 아이콘의 높이가 같게 하기 위해 넣음
            Text(
              ' ',
              style: TextStyle(fontSize: circle_size/3, fontWeight: FontWeight.bold),
            ),
          if(goalPlayer[position_player[pos.position]]! > 0)
            Text(
              List.filled(goalPlayer[position_player[pos.position]]!, 'g').join(),
              style: TextStyle(fontSize: circle_size/3, fontWeight: FontWeight.bold),
            ),
          if(assistPlayer[position_player[pos.position]]! > 0)
            Text(
              List.filled(assistPlayer[position_player[pos.position]]!, 'a').join(),
              style: TextStyle(fontSize: circle_size/3, fontWeight: FontWeight.bold),
            ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              shape: CircleBorder(),
              padding: EdgeInsets.all(8),
              minimumSize: Size(circle_size, circle_size),
              // 포지션에 따라 버튼 색상을 다르게 설정할 수도 있습니다
              backgroundColor: getPositionColor(pos.position),
            ),
            onPressed: () => onPositionPressed(context, pos.position, position_player, playerData),
            child: Text(
              pos.position.length > 3 ? pos.position.substring(0, 3) : pos
                  .position,
              style: TextStyle(fontSize: circle_size / 3, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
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
  if (position.contains('W') || position.contains('F') || position.contains('S')) return Colors.red;
  return Colors.grey;
}

// 버튼 클릭 이벤트 처리
void onPositionPressed(BuildContext context, String containsValue, Map<String, String> position_player, Map<String, Map<String, double>> playerData) {
   print('$containsValue 버튼이 클릭되었습니다');
   showStats(context, position_player[containsValue]!, playerData);
}

//팝업창 - 스탯
void showStats(BuildContext context, String playerName, Map<String, Map<String, double>> playerData) {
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
