"""임베디드_기말_주요함수_정리.py 의 ex_* 함수를 기능별 폴더의 독립 실행 파일로 뽑는다.
정리 파일을 고친 뒤:  python final/_generate.py
- 아래 PLAN 에 있는 파일만 덮어씀. 10_sensor, 20_past_exam, 07_arduino 변형, 손으로 쓴 파일은 안 건드림.
- 인증키는 자리표시자로 들어감 → Pi 에서 sh ~/final/_put_key.sh 로 채움 (git 에는 키가 안 올라감)
"""
import ast
import importlib.util
import os
import textwrap

out = os.path.dirname(os.path.abspath(__file__))
notes_path = os.path.join(out, "..", "임베디드_기말_주요함수_정리.py")
src = open(notes_path, encoding="utf-8").read()
lines = src.splitlines()
tree = ast.parse(src)
funcs = {n.name: n for n in tree.body if isinstance(n, ast.FunctionDef)}

spec = importlib.util.spec_from_file_location("notes", notes_path)
notes = importlib.util.module_from_spec(spec)
spec.loader.exec_module(notes)          # 모듈 레벨엔 import 가 없어서 PC 에서도 로드됨

KEY_LINE = "encoded_key = '여기에_일반인증키(Encoding)_붙여넣기'   # 일반 인증키(Encoding) — Pi 에선 _put_key.sh 가 채워 둠"

# (폴더, 파일명, 함수, 템플릿들, 기능, 핀, URL, 키워드, 메모)
PLAN = [
    ("01_flask_basic", "01_hello.py", "ex_hello", [],
     "Flask 기본 Hello World + 고정 라우팅 + URL 변수(<name>)", "-",
     "/  /led/on  /led/off  /user/<name>",
     "flask 기본 hello 웹서버 시작 app.run 라우팅 route 이름 출력", ""),
    ("01_flask_basic", "02_led_fixed.py", "ex_led_fixed", [],
     "고정 URL 로 LED 켜기/끄기", "LED 4", "/led/on  /led/off  /gpio/cleanup",
     "LED 켜기 끄기 고정 URL 라우팅 GPIO.output cleanup", ""),
    ("01_flask_basic", "03_led_dynamic.py", "ex_led_bracket", [],
     "동적 라우팅 /led/<state> 로 LED", "LED 4", "/led/on  /led/off  (/led/<state>)",
     "동적 라우팅 꺾쇠 URL 변수 <state> LED", ""),
    ("01_flask_basic", "04_led_query.py", "ex_led_query_error", [],
     "쿼리스트링 ?state=on/off 로 LED + 없거나 틀리면 에러 문자열", "LED 4",
     "/led?state=on  /led?state=off  /led  /led?state=abc",
     "쿼리스트링 request.args.get 기본값 에러 처리 물음표 파라미터", ""),
    ("01_flask_basic", "05_query_two.py", "ex_v1_query_two", [],
     "쿼리스트링 2개 ?pin=&state= 로 LED 여러 개 중 하나 제어", "LED 23 24 25",
     "/led?pin=23&state=on", "쿼리스트링 2개 파라미터 여러 LED 핀 선택 int 변환 Wrong pin", ""),

    ("02_flask_html", "01_index_fetch.py", "ex_index_fetch", ["index.html", "style.css"],
     "HTML 버튼 2개 → fetch('/led/on') → 결과를 #result 에 표시", "LED 4",
     "/  /led/on  /led/off", "HTML 버튼 fetch render_template templates static css 웹페이지 index.html 자바스크립트", ""),
    ("02_flask_html", "02_homeLED.py", "ex_homeled", ["homeLED.html"],
     "LED 3개를 딕셔너리로 관리 + Jinja2 for 문으로 표 + 링크로 on/off", "LED 23(빨강) 24(노랑) 25(초록)",
     "/  /<changePin>/<action>  예) /23/on", "homeLED 딕셔너리 pins Jinja2 템플릿 변수 for if LED 3개 상태 표시", ""),

    ("03_flask_sensor", "01_button_web.py", "ex_v2_button", [],
     "버튼 상태를 웹으로 확인 (누름/안 누름)", "버튼 15 (pull-down)", "/button",
     "버튼 상태 웹 GPIO.input pressed released 스위치", ""),
    ("03_flask_sensor", "02_pwm_web.py", "ex_v3_pwm", [],
     "URL 로 PWM 듀티비 바꾸기 → LED 밝기", "LED 18 (PWM 50Hz)", "/bright/<duty>  예) /bright/30",
     "PWM 밝기 듀티비 ChangeDutyCycle URL 숫자 int 0~100", ""),
    ("03_flask_sensor", "03_distance_web.py", "ex_v4_distance", [],
     "초음파 거리를 웹으로 반환 (센서 응답 없으면 sensor error)", "TRIG 23  ECHO 24", "/distance",
     "초음파 HC-SR04 거리 cm 웹 get_distance timeout", ""),
    ("03_flask_sensor", "04_adc_web.py", "ex_v5_adc", [],
     "MCP3008 채널 값을 웹으로 (가변저항/LDR/조이스틱 아무거나)", "MCP3008 SPI CE0", "/adc/<ch>  예) /adc/0",
     "MCP3008 ADC readadc spidev 가변저항 아날로그 전압 채널 웹", ""),
    ("03_flask_sensor", "05_sensor_dashboard.py", "ex_v8_sensor_dashboard", ["sensor.html", "style.css"],
     "센서 대시보드: 버튼 4개(거리/조도/LED on/off) → fetch → #result", "TRIG 23  ECHO 24  LED 20  LDR=MCP3008 CH0",
     "/  /distance  /ldr  /led/on  /led/off", "대시보드 초음파 조도 LDR 어두움 밝음 Dark Bright 500 LED fetch 버튼 여러 개 중간+기말 조합", ""),

    ("04_mqtt", "01_flask_mqtt.py", "ex_flask_mqtt", ["main.html"],
     "웹에서 /LED/on → inTopic 에 '1' publish → NodeMCU LED ON (강의 py_mqtt_client.py)", "- (NodeMCU 쪽은 07_arduino/02_mqtt_esp8266)",
     "/  /LED/on  /LED/off", "MQTT paho publish inTopic flask NodeMCU LED 웹 broker localhost 1883 loop_start",
     "확인: 다른 터미널에서 mosquitto_sub -d -t inTopic"),
    ("04_mqtt", "02_mqtt_sub.py", "ex_mqtt_subscribe", [],
     "outTopic 구독해서 받은 메시지 출력 (= mosquitto_sub -t outTopic)", "-", "-",
     "MQTT subscribe 구독 on_message on_connect payload decode loop_forever outTopic",
     "확인: mosquitto_pub -t outTopic -m hi"),

    ("05_api", "01_today_forecast.py", "ex_forecast", [],
     "기상청 초단기실황 API → 기온(T1H) 출력 (강의 today_forecast.py)", "-", "-",
     "날씨 공공데이터 API requests json 기온 T1H 초단기실황 인증키 serviceKey",
     "base_date 가 고정값 → 오늘 날짜로 바꿔야 결과 나옴 (02_base_time.py 참고)"),
    ("05_api", "02_base_time.py", "ex_v6_forecast_today", [],
     "오늘 날짜/시각으로 base_date, base_time 만들기", "-", "-",
     "base_date base_time 오늘 날짜 datetime now strftime timedelta 40분", ""),
    ("05_api", "03_weather_buttons.py", "ex_v7_weather_buttons", ["weather.html", "style.css"],
     "날씨 버튼 페이지: 기온/풍속/습도 버튼 → fetch → #result (Lec10 퀴즈형, 최신 base_time 자동)", "-",
     "/  /temp  /wind  /humi", "날씨 버튼 기온 풍속 습도 T1H WSD REH fetch 최신 base_time 10분 resultCode 00 퀴즈", ""),

    ("06_process_cron", "01_process.py", "ex_process", [],
     "& 로 백그라운드 실행 → ps / netstat / kill 연습용 Flask", "LED 4", "/led/<state>",
     "프로세스 백그라운드 & ps kill netstat 포트 5000",
     "~/final/py 01_process.py &   →  ps -ef | grep process  →  kill PID"),
    ("06_process_cron", "02_cron_led.py", "ex_cron_led", [],
     "LED 1초 간격 5번 깜빡 후 종료 (cron / rc.local 에 등록하는 그 코드)", "LED 4", "-",
     "cron crontab 부팅 자동 실행 rc.local daemon LED 5번",
     "crontab -e → * * * * * /home/semin/final/py /home/semin/final/06_process_cron/02_cron_led.py"),
]

TEMPLATES = {
    "index.html": ("templates", notes.INDEX_HTML),
    "homeLED.html": ("templates", notes.HOMELED_HTML),
    "main.html": ("templates", notes.MAIN_HTML),
    "weather.html": ("templates", notes.WEATHER_HTML),
    "sensor.html": ("templates", notes.SENSOR_HTML),
    "style.css": ("static", notes.STYLE_CSS),
}


def body_of(fn):
    node = funcs[fn]
    doc = ast.get_docstring(node)
    first = node.body[1] if doc else node.body[0]
    start = first.lineno - 1
    if getattr(first, "decorator_list", None):
        start = first.decorator_list[0].lineno - 1
    return textwrap.dedent("\n".join(lines[start:node.end_lineno]))


def write(path, text):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "w", encoding="utf-8", newline="\n") as f:
        f.write(text)


for folder, fname, fn, tpls, what, pins, url, kw, memo in PLAN:
    keep = []
    for ln in body_of(fn).splitlines():
        s = ln.strip()
        if s == "_make_templates()":
            continue
        if s.startswith("encoded_key = service_key"):
            ln = ln[: len(ln) - len(ln.lstrip())] + KEY_LINE
        if s.startswith("return base_date, base_time"):   # 함수 밖이라 return 불가
            continue
        keep.append(ln)
    head = ["#-*-coding:utf-8-*-",
            "# 기능: " + what,
            "# 핀:   " + pins,
            "# URL:  " + url,
            "# 키워드: " + kw,
            "# 실행: ~/final/py " + fname + "   (종료 Ctrl+C)" + ("   템플릿: " + ", ".join(tpls) if tpls else ""),
            ("# 메모: " + memo) if memo else None,
            "# (정리 파일의 " + fn + " 에서 자동 생성)",
            ""]
    text = "\n".join(h for h in head if h is not None) + "\n" + "\n".join(keep).rstrip() + "\n"
    ast.parse(text)
    write(os.path.join(out, folder, fname), text)
    for t in tpls:
        sub, content = TEMPLATES[t]
        write(os.path.join(out, folder, sub, t), content)

# 아두이노 강의 코드 2개 (스케치 파일은 같은 이름 폴더 안에 있어야 IDE 가 연다)
INO = [
    ("01_blink", notes.NODEMCU_BLINK,
     ["기능: LED 2초 켜고 1초 끄기 반복 (강의: 예제 > 01.Basics > Blink 수정)",
      "핀:   D0 ─ 220Ω ─ LED(+), LED(-) ─ GND",
      "토픽: -",
      "키워드: 아두이노 NodeMCU blink LED 깜빡 pinMode digitalWrite delay setup loop"]),
    ("02_mqtt_esp8266", notes.NODEMCU_MQTT,
     ["기능: inTopic 구독('1' → 내장 LED ON, '0' → OFF) + 2초마다 outTopic 에 hello world #N 게시 (강의 예제)",
      "핀:   내장 LED (BUILTIN_LED, active LOW → LOW 가 켜짐)",
      "토픽: 구독 inTopic / 게시 outTopic",
      "키워드: 아두이노 NodeMCU MQTT PubSubClient WiFi ssid password mqtt_server callback publish subscribe"]),
]
for name, code, head in INO:
    text = "\n".join("// " + h for h in head) + \
        "\n// 업로드: Tools > Board > NodeMCU 1.0 (ESP-12E Module), Tools > Port > COM#, → 버튼\n" + \
        "// (정리 파일의 NODEMCU_* 에서 자동 생성)\n\n" + code.lstrip("\n")
    write(os.path.join(out, "07_arduino", name, name + ".ino"), text)

print("생성 완료:", len(PLAN), "개 + 아두이노 2개")
