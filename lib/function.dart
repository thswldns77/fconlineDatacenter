import 'dart:convert';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http; //http 패키지 임포트
import 'dart:io';
import 'package:google_mobile_ads/google_mobile_ads.dart';

late final String API_KEY;
late final String API_KEY_SOURCE;

const String _apiKeyFromDartDefine = String.fromEnvironment(
  'API_KEY',
  defaultValue: '',
);

void initApiEnv() {
  final configuredKey = _apiKeyFromDartDefine.trim();
  if (configuredKey.isNotEmpty) {
    API_KEY = configuredKey;
    API_KEY_SOURCE = 'dart-define';
    return;
  }
  API_KEY = '';
  API_KEY_SOURCE = 'missing';
}

bool get hasApiKey => API_KEY.isNotEmpty;
// 로딩
void showLoadingDialog(BuildContext context) {
  showDialog(
    context: context,
    barrierDismissible: false, // 로딩 중 다른 영역 클릭 방지
    builder: (BuildContext context) {
      return Center(
        child: CircularProgressIndicator(), // 로딩 인디케이터
      );
    },
  );
}

//spinner
class Spinner extends StatefulWidget {
  final List<String> items;
  final String? initialValue;
  final ValueChanged<String> onChanged;
  final int maxTextLength; // 텍스트 최대 길이 제한
  final double width; // Spinner 너비 설정

  const Spinner({
    Key? key,
    required this.items,
    this.initialValue,
    required this.onChanged,
    this.maxTextLength = 10, // 기본값 설정
    this.width = 120.0, // 기본값: 너비 120
  }) : super(key: key);

  @override
  _SpinnerState createState() => _SpinnerState();
}

class _SpinnerState extends State<Spinner> {
  String? selectedValue;

  @override
  void initState() {
    super.initState();
    selectedValue = widget.initialValue ?? widget.items.first;
  }

  String truncateText(String text, int maxLength) {
    if (text.length > maxLength) {
      return '${text.substring(0, maxLength)}...';
    }
    return text;
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.width,
      child: DropdownButton<String>(
        value: selectedValue,
        isExpanded: true, // 드롭다운 메뉴가 전체 너비를 차지하도록 설정
        alignment: Alignment.center, // 기본 상태에서 텍스트를 중앙 정렬
        items: widget.items.map((item) {
          return DropdownMenuItem<String>(
            value: item,
            child: Align(
              alignment: Alignment.centerLeft, // 드롭다운 메뉴 항목은 왼쪽 정렬
              child: Text(
                truncateText(item, widget.maxTextLength),
                maxLines: 1, // 한 줄로 표시 제한
                overflow: TextOverflow.ellipsis, // 잘릴 경우 "..." 표시
              ),
            ),
          );
        }).toList(),
        onChanged: (newValue) {
          setState(() {
            selectedValue = newValue;
          });
          widget.onChanged(newValue!);
        },
        underline: Container(
          height: 1, // 밑줄 두께
          color: Colors.black12, // 밑줄 색상
        ),
        selectedItemBuilder: (BuildContext context) {
          return widget.items.map((item) {
            return Align(
              alignment: Alignment.center, // 기본 상태에서 중앙 정렬
              child: Text(
                truncateText(item, widget.maxTextLength),
                maxLines: 1, // 한 줄로 표시 제한
                overflow: TextOverflow.ellipsis, // 잘릴 경우 "..." 표시
              ),
            );
          }).toList();
        },
      ),
    );
  }
}

// api 통신

final String SPID = "https://open.api.nexon.com/static/fconline/meta/spid.json";
final String PositionURL =
    "https://open.api.nexon.com/static/fconline/meta/spposition.json";
Map<int, String> playerNameDictionary = {};
Map<int, String> playerPositionDictionary = {};
Future<void> getName() async {
  //여기에 api 통신 코드 작성
  String requestUrl = SPID;
  try {
    final response = await http.get(
      Uri.parse(requestUrl),
    );
    if (response.statusCode == 200) {
      // 성공적으로 데이터 가져오기
      final decodedData = utf8.decode(response.bodyBytes);
      final data = json.decode(decodedData);
      playerNameDictionary = {
        for (var item in data) item['id'] as int: item['name'] as String
      };
    } else {
      // 오류 처리
      throw Exception('Failed to load data: ${response.statusCode}');
    }
  } catch (e) {
    print("1Error occurred: $e");
  }
}

Future<void> getPosition() async {
  //여기에 api 통신 코드 작성
  String requestUrl = PositionURL;
  try {
    final response = await http.get(
      Uri.parse(requestUrl),
    );
    if (response.statusCode == 200) {
      // 성공적으로 데이터 가져오기
      final decodedData = utf8.decode(response.bodyBytes);
      final data = json.decode(decodedData);
      print(data);
      playerPositionDictionary = {
        for (var item in data) item['spposition'] as int: item['desc'] as String
      };
    } else {
      // 오류 처리
      throw Exception('Failed to load data: ${response.statusCode}');
    }
  } catch (e) {
    print("1Error occurred: $e");
  }
}

String convertToKSTFormatted(String utcTime) {
  // UTC 시간을 DateTime 객체로 파싱
  DateTime utcDateTime = DateTime.parse(utcTime);

  // KST는 UTC보다 9시간 빠르므로 Duration 추가
  DateTime kstDateTime = utcDateTime.add(Duration(hours: 9));

  // 원하는 형식으로 변환
  DateFormat formatter = DateFormat("MM.dd HH:mm");
  return formatter.format(kstDateTime);
}

// 데이터 저장
Future<void> saveShared(String name, String value) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setString(name, value); // 이거 await 필요 없을 것 같은데
}

// 데이터 로드
Future<String?> loadShared(String name) async {
  final prefs = await SharedPreferences.getInstance();
  return prefs.getString(name);
}

// 데이터 초기화
Future<void> clearSharedPreferences() async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.clear(); // 모든 데이터 초기화
  print("SharedPreferences 데이터가 초기화되었습니다.");
}

class AdManager {
  // singleton instance
  static AdManager instance = AdManager();

  // 스크린 별로 사용될 BannerAd 객체들
  BannerAd? firstScreenAd;
  BannerAd? secondScreenAd;
  BannerAd? playersStatsAd;
  BannerAd? statsofMatchesAd;
  BannerAd? secondScreenBAd;
  BannerAd? playersStatsBAd;
  BannerAd? statsofMatchesBAd;

  AdManager({
    this.firstScreenAd,
    this.secondScreenAd,
    this.playersStatsAd,
    this.statsofMatchesAd,
    this.secondScreenBAd,
    this.playersStatsBAd,
    this.statsofMatchesBAd,
  });

  // AdManager 객체 초기화
  factory AdManager.init() => instance = AdManager(
        firstScreenAd: _loadBannerAd(),
        secondScreenAd: _loadBannerAd(),
        playersStatsAd: _loadBannerAd(),
        statsofMatchesAd: _loadBannerAd(),
        secondScreenBAd: _loadBannerAd(),
        playersStatsBAd: _loadBannerAd(),
        statsofMatchesBAd: _loadBannerAd(),
      );
}

// BannerAd 객체를 로드하는 함수
BannerAd _loadBannerAd() {
  const String androidBannerAdUnitId =
      'ca-app-pub-3940256099942544/6300978111'; //광고 테스트 id
  const String iosBannerAdUnitId =
      'ca-app-pub-3940256099942544/2934735716'; // iOS 테스트 id

  String adUnitId = androidBannerAdUnitId;
  if (Platform.isIOS) adUnitId = iosBannerAdUnitId;

  return BannerAd(
    adUnitId: adUnitId,
    request: const AdRequest(),
    size: AdSize.banner,
    listener: BannerAdListener(),
  )..load();
}

class FullWidthBannerAd extends StatelessWidget {
  final BannerAd? bannerAd;
  final double sidePadding;

  const FullWidthBannerAd(
      {super.key, required this.bannerAd, this.sidePadding = 0});

  @override
  Widget build(BuildContext context) {
    if (bannerAd != null) {
      return SizedBox(
          width: MediaQuery.of(context).size.width - sidePadding * 2,
          height: bannerAd!.size.height.toDouble(),
          child: AdWidget(ad: bannerAd!));
    } else {
      return const SizedBox(width: 0, height: 0);
    }
  }
}
