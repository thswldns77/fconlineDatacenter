import 'package:flutter/material.dart';
import 'package:flutter_fconline/function.dart';
import 'package:flutter_fconline/secondScreen.dart';
import 'package:flutter_fconline/analytics_widgets.dart';
import 'package:google_fonts/google_fonts.dart';

class ValueCompare extends StatelessWidget {
  final String nickname;
  final String nickname2;
  final String nickname3;
  final String nickname4;
  ValueCompare({
    required this.nickname,
    required this.nickname2,
    required this.nickname3,
    required this.nickname4,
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
                  child: valueComparison(
                    nickname: nickname,
                    nickname2: nickname2,
                    nickname3: nickname3,
                    nickname4: nickname4,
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

class valueComparison extends StatefulWidget {
  final String nickname;
  final String nickname2;
  final String nickname3;
  final String nickname4;

  valueComparison(
      {required this.nickname,
      required this.nickname2,
      required this.nickname3,
      required this.nickname4}); // 생성자로 값 전달

  @override
  _valueComparison createState() => _valueComparison();
}

class _valueComparison extends State<valueComparison> {
  String nickname = "";
  String nickname2 = "";

  List<Map<String, dynamic>> comparisonData = [];
  bool showGraph_compare = false;
  Map<String, double> player1_g = {};
  Map<String, double> player2_g = {};

  String? choice;

  List<Map<String, dynamic>> compare(
      Map<String, double> player1, Map<String, double> player2) {
    List<Map<String, dynamic>> comparisonData = player1.keys.map((key) {
      double player1_data = player1[key] ?? 0.0;
      double player2_data = player2[key] ?? 0.0;
      double difference = player1_data - player2_data;
      return {
        "key": key,
        "player1": player1_data,
        "player2": player2_data,
        "difference": difference,
      };
    }).toList();

    return comparisonData;
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    setState(() {
      nickname = widget.nickname;
      nickname2 = widget.nickname;
      choice = rateData[0];
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "지표 선택",
          style: GoogleFonts.ibmPlexSans(
              fontSize: 16, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: Spinner(
                items: rateData,
                onChanged: (value) {
                  choice = value;
                  print('Selected value: $value');
                },
                maxTextLength: 30,
                width: 230,
              ),
            ),
            const SizedBox(width: 10),
            ElevatedButton(
              onPressed: () {
                showMyDialog(context, choice!);
              },
              child: const Text('비교'),
            ),
          ],
        ),
        const SizedBox(height: 20),
        Text(
          "유저 비교",
          style: GoogleFonts.ibmPlexSans(
              fontSize: 16, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: Spinner(
                items: several_match_ids.keys.toList(),
                onChanged: (value) {
                  nickname = value;
                  print('Selected value: $value');
                },
                width: 110,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Spinner(
                items: several_match_ids.keys.toList(),
                onChanged: (value2) {
                  nickname2 = value2;
                  print('Selected value: $value2');
                },
                width: 110,
              ),
            ),
            const SizedBox(width: 10),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  player1_g = cal(nickname);
                  player2_g = cal(nickname2);
                  comparisonData = compare(player1_g, player2_g);
                  showGraph_compare = true;
                });
                if (showGraph_compare)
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
                                color: Colors.blue.shade700,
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
                                  child: Text(nickname,
                                      textAlign: TextAlign.center,
                                      style: headerTextStyle)),
                              Expanded(
                                  flex: 2,
                                  child: Text(nickname2,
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
                          padding: const EdgeInsets.symmetric(vertical: 12.0),
                          decoration: BoxDecoration(
                            border: Border(
                              bottom: BorderSide(
                                color: Colors.grey.shade200,
                                width: 1.0,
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
                                  child: Text(
                                      entry['player1'].toStringAsFixed(1),
                                      textAlign: TextAlign.center,
                                      style: contentTextStyle)),
                              Expanded(
                                  flex: 2,
                                  child: Text(
                                      entry['player2'].toStringAsFixed(1),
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
                        backgroundColor: Colors.white,
                        title: Text(
                          '비교',
                          style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.blue.shade900),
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
              },
              child: const Text('비교'),
            ),
          ],
        ),
      ],
    );
  }
}
