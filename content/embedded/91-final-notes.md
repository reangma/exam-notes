# 기말 주요함수 정리 노트

[기말 코드 전체](90-final-code.html)의 `01`~`06` 폴더는 이 노트의 `ex_*` 함수에서 자동으로 만든 것입니다. Pi 에서는 `~/final/99_notes_정리.py` 로 같은 파일을 볼 수 있습니다.

````python
#-*-coding:utf-8-*-
"""
임베디드 IoT 프로그래밍 — 기말고사 범위 주요 함수 & 코드 정리 (Lec 7, 8, 10)
※ 시험은 코딩 문제만 → "빈칸 없이 처음부터 쓸 수 있어야 하는 코드" 위주로 정리

구성
  0. 한 장 요약          : 시험장 들어가기 전에 볼 뼈대 5개
  1. Flask 기본          : Flask(__name__), @app.route, return, app.run
  2. 라우팅 3가지         : 고정 URL / 동적 라우팅 <변수> / 쿼리스트링 request.args.get
  3. Flask + GPIO        : LED on/off, /gpio/cleanup
  4. 템플릿              : render_template, Jinja2 {{ }} {% %}, **templateData, url_for
  5. HTML · JS · CSS     : fetch().then(), 화살표 함수, flexbox            (Lec 7 index.html)
  6. homeLED            : pins 딕셔너리로 LED 3개 제어                   (Lec 8)
  7. 공공데이터 API       : requests.get, json.loads, 딕셔너리 꺼내기        (Lec 7 today_forecast.py)
  8. 프로세스·cron·daemon : ps, netstat, kill, &, nohup, crontab, shebang, rc.local
  9. 네트워크·원격접속     : 포트번호, ifconfig, dhcpcd.conf, 포트포워딩, SSH, VSCode 디버깅 단축키
 10. NodeMCU (아두이노 C) : setup/loop, pinMode, digitalWrite, delay, mqtt_esp8266
 11. MQTT               : mosquitto 명령어, paho-mqtt(Client, connect, loop_start, publish)
 12. 가상환경 & 실행 명령어
 13. 예상 변형 문제        : 강의 코드를 조금 바꿔 내면 이렇게 쓴다 + 과거 퀴즈·중간고사 출제 패턴
 14. 실습별 예제 함수      : RPi 에서 이 파일을 실행하면 번호로 골라 돌려볼 수 있음

※ 예제를 하나씩 펼친 "시험 스타일 독립 파일" → 옆 폴더 final/ (RPi 에는 ~/final/, 지도는 final/00_INDEX.py)
  폴더 설명은 final/README.md.  이 파일을 고치면 python final/_generate.py
※ 아무 PC 에서나 열어볼 수 있도록 RPi.GPIO / flask / paho 는 각 예제 함수 안에서 import 한다.
  (시험 코드에서는 평소처럼 파일 맨 위에 import 하면 된다)
※ RPi 실행: ~/Flask/.venv/bin/python 파일.py  (V5, V8 은 spidev 가 venv 에 없어서
  PYTHONPATH=/usr/lib/python3/dist-packages 를 붙이거나 venv 에 pip install spidev)
※ HTML 파일은 아래 문자열 상수(INDEX_HTML 등)에 넣어 두었고, 예제를 실행하면
  이 파일 옆에 templates/ 와 static/ 폴더를 만들어 자동으로 저장한다.
"""


# =============================================================================
# 0. 한 장 요약 — 이 5개만 손으로 쓸 수 있으면 대부분 커버됨
# =============================================================================
#
# ① Flask 최소 뼈대 ---------------------------------------------------------
#
#   from flask import Flask
#   app = Flask(__name__)
#
#   @app.route("/")
#   def helloworld():
#       return "Hello World"
#
#   if __name__ == "__main__":
#       app.run(host="0.0.0.0")
#
# ② Flask + LED (동적 라우팅) ------------------------------------------------
#
#   from flask import Flask
#   import RPi.GPIO as GPIO
#   app = Flask(__name__)
#   LED = 4
#   GPIO.setmode(GPIO.BCM)
#   GPIO.setup(LED, GPIO.OUT, initial=GPIO.LOW)
#
#   @app.route("/led/<state>")
#   def led(state):
#       if state == "on":
#           GPIO.output(LED, GPIO.HIGH)
#           return "LED ON"
#       else:
#           GPIO.output(LED, GPIO.LOW)
#           return "LED OFF"
#
# ③ 쿼리스트링  /led?state=on ----------------------------------------------
#
#   from flask import Flask, request
#   @app.route("/led")
#   def led():
#       state = request.args.get("state", "error")
#
# ④ 템플릿 렌더링 ----------------------------------------------------------
#
#   from flask import Flask, render_template
#   templateData = {'pins': pins}
#   return render_template('homeLED.html', **templateData)    # templates/ 폴더 안
#
# ⑤ Flask 에서 MQTT 게시 ---------------------------------------------------
#
#   import paho.mqtt.client as mqtt
#   mqttc = mqtt.Client()
#   mqttc.publish('inTopic', '1')
#   ...
#   if __name__ == "__main__":
#       mqttc.connect('localhost', 1883, 60)
#       mqttc.loop_start()
#       app.run(host='0.0.0.0', debug=False)
#
# ⑥ NodeMCU LED 깜빡 (C) ---------------------------------------------------
#
#   int led_pin = D0;
#   void setup() { pinMode(led_pin, OUTPUT); }
#   void loop()  { digitalWrite(led_pin, HIGH); delay(2000);
#                  digitalWrite(led_pin, LOW);  delay(1000); }


# =============================================================================
# 1. Flask 기본 — app_start.py
# =============================================================================
#
# Flask 란?
#   파이썬 경량 웹 프레임워크. (Django = 풀스택, 다 들어있음 / Flask = 핵심만, 필요한 건 직접 추가)
#   werkzeug(WSGI 코어 + URL 라우팅) + jinja2(템플릿 엔진) 를 같이 배포
#   WSGI = 웹서버와 웹 어플리케이션 사이의 인터페이스
#
# from flask import Flask
#   의미 : flask 모듈에서 Flask 클래스를 가져옴
#   같이 쓰는 것 : from flask import Flask, request, render_template
#
# app = Flask(__name__)
#   의미 : Flask 웹서버 객체 생성
#   __name__ : 이 파일을 직접 실행하면 "__main__", 다른 파일에서 import 하면 모듈명("app_start")
#
# @app.route("/")
#   의미 : route 데코레이터. 클라이언트가 이 URL 을 요청하면 바로 아래 함수(뷰 함수)를 호출
#   예   : @app.route("/helloworld") → http://localhost:5000/helloworld 요청 시 호출
#   주의 : 데코레이터 바로 다음 줄에 def 가 와야 함. 뷰 함수 이름은 서로 겹치면 안 됨!
#          (AssertionError: View function mapping is overwriting an existing endpoint function)
#
# def helloworld():
#     return "Hello World"
#   의미 : 뷰 함수. 클라이언트에 응답(response)해야 하므로 return 이 반드시 있어야 함
#   반환 : 문자열 → 웹페이지 <body> 안에 들어감. HTML 문자열("<h1>..</h1>"), JSON 도 가능
#   주의 : return 을 빼먹으면 None 반환 → TypeError (The view function did not return a valid response)
#
# if __name__ == "__main__":
#     app.run(host="0.0.0.0")
#   의미 : 이 파일을 직접 실행했을 때만 웹서버 실행
#   host="0.0.0.0" : RPi 의 모든 IP 로 접속 허용 (자기 IP 를 모를 때). 실제 IP 를 써도 됨
#                    host 를 안 주면 기본 127.0.0.1 → RPi 자신만 접속 가능, 폰/PC 에서 안 됨!
#   port 기본값 = 5000.  바꾸려면 app.run(host="0.0.0.0", port=8080)
#   debug=True  : 코드 수정 시 자동 재시작 + 에러 페이지 (실습은 debug=False)
#
# 접속 주소
#   RPi 자신        : http://localhost:5000/   =  http://127.0.0.1:5000/
#   같은 망의 PC/폰 : http://<RPi IP>:5000/    예) http://192.168.137.243:5000/
#   RPi IP 확인     : $ ifconfig → 유선 eth0 / 무선 wlan0 의 inet


# =============================================================================
# 2. 라우팅 3가지 — 시험 핵심
# =============================================================================
#
# (A) 고정 URL : URL 마다 함수 하나씩                                  (app_stary.py)
#
#   @app.route("/led/on")
#   def led_on():
#       return "LED ON"
#
#   @app.route("/led/off")
#   def led_off():
#       return "LED OFF"
#
# (B) 동적 라우팅 : URL 일부를 <변수> 로 받아 함수 인자로              (app_start_bracket.py)
#
#   @app.route('/user/<name>')
#   def index(name):                                   ← <name> 과 매개변수 이름이 같아야 함
#       return "<h1>Hello World, {}!</h1>".format(name)
#
#   @app.route("/led/<state>")
#   def led(state):
#       if state == "on": ...
#
#   - <변수> 로 받은 값은 항상 "문자열" → 숫자로 쓰려면 int(changePin)   (Lec 8 homeLED)
#   - 또는 컨버터 사용: @app.route("/pwm/<int:duty>") → duty 가 바로 int     (강의 외 참고)
#   - 변수 여러 개 : @app.route("/<changePin>/<action>")  → def action(changePin, action):
#
# (C) 쿼리스트링 : URL ? 뒤에 파라미터=값                         (app_start_query_string.py)
#
#   주소 : http://localhost:5000/led?state=on
#          엔드포인트?파라미터=값&파라미터=값      (여러 개는 & 로 연결)
#
#   from flask import Flask, request                  ← request 를 import 해야 함!
#
#   @app.route("/led")                                ← route 에는 ? 뒤를 안 씀
#   def led():
#       state = request.args.get("state")             ← 없으면 None
#       state = request.args.get("state", "error")    ← 없으면 기본값 "error"
#
#   request.args.get("이름")  : 쿼리스트링에서 값 꺼내기 (문자열)
#   request.args["이름"]      : 없으면 400 Bad Request 에러 → get 이 안전
#
# GET vs POST
#   GET  : 요청 정보를 URL 의 ? 뒤 쿼리스트링으로 전송 (주소창에 보임)
#   POST : 요청 정보를 HTTP body 에 담아 전송 (주소창에 안 보임)
#   Flask 기본은 GET 만 받음. POST 도 받으려면 @app.route("/x", methods=["GET", "POST"])


# =============================================================================
# 3. Flask + GPIO — LED 제어 (회로: GPIO4 ─ 220Ω ─ LED(+) , LED(-) ─ GND)
# =============================================================================
#
# 핵심 패턴
#   1) 파일 위쪽(전역)에서 GPIO 설정을 한 번만 한다
#        LED = 4
#        GPIO.setmode(GPIO.BCM)
#        GPIO.setup(LED, GPIO.OUT, initial=GPIO.LOW)
#   2) 뷰 함수 안에서는 GPIO.output() 만 한다
#   3) 정리는 별도 URL 로:
#        @app.route("/gpio/cleanup")
#        def gpio_cleanup():
#            GPIO.cleanup()
#            return "GPIO CLEANUP"
#      주의 : cleanup 후에는 setup 이 풀려서 /led/on 을 다시 부르면 에러 → 서버 재시작 필요
#
# 쿼리스트링 + 에러 처리 버전 (app_start_query_string_error.py) — 분기 4개 외우기
#
#   state = request.args.get("state", "error")
#   if state == "on":
#       GPIO.output(LED, GPIO.HIGH)
#   elif state == "off":
#       GPIO.output(LED, GPIO.LOW)
#   elif state == "error":
#       return "Query string 'state' is not sent"     # ?state= 자체가 없을 때
#   else:
#       return "Wrong query string is sent"           # ?state=abc 처럼 이상한 값
#   return "LED " + state                             # on/off 일 때만 여기 도달
#
#   /led             → Query string 'state' is not sent
#   /led?state=on    → LED on
#   /led?state=off   → LED off
#   /led?state=abc   → Wrong query string is sent
#   /led?stat=on     → Query string 'state' is not sent   (파라미터 이름 오타)


# =============================================================================
# 4. 템플릿 — render_template + Jinja2
# =============================================================================
#
# 폴더 구조 (이름 고정! 철자 틀리면 TemplateNotFound)
#   프로젝트/
#   ├── index.py            ← Flask 코드
#   ├── templates/          ← HTML 파일 (render_template 이 여기서 찾음)
#   │   └── index.html
#   └── static/             ← css, js, 이미지 등 정적 파일
#       └── style.css
#
# render_template("index.html")
#   의미 : templates/ 안의 html 을 Jinja2 로 처리해서 응답으로 돌려줌
#   import : from flask import render_template
#
# render_template('homeLED.html', **templateData)
#   templateData = {'pins': pins}
#   **딕셔너리 = 키워드 인자로 풀어서 넘김 → render_template('homeLED.html', pins=pins) 와 같음
#   HTML 안에서는 키 이름(pins) 으로 사용
#
# Jinja2 문법 (HTML 안에 쓰는 코드 조각)
#   {{ 값 }}             : 출력문     {{ pins[pin].name }}  {{ message }}
#   {% if 조건 %}         : 조건문     {% if pins[pin].state == True %} ... {% else %} ... {% endif %}
#   {% for x in 리스트 %} : 반복문     {% for pin in pins %} ... {% endfor %}   ← 딕셔너리면 키를 순회
#   주의 : endif / endfor 꼭 닫기.  딕셔너리 값은 pins[pin].name  또는 pins[pin]['name'] 둘 다 됨
#
# url_for('static', filename='style.css')
#   의미 : Flask 내부 링크 생성 → "/static/style.css" 를 만들어 줌
#   사용 : <link rel="stylesheet" href="{{ url_for('static', filename='style.css') }}">
#          rel = 연결 관계(stylesheet), href = 연결할 파일 경로


# =============================================================================
# 5. HTML · JavaScript · CSS  (Lec 7 index.py + index.html + style.css)
# =============================================================================
#
# 동작 흐름
#   브라우저에서 "/" 접속 → home() 이 index.html 반환
#   → [LED ON] 버튼 클릭 → JS led_on() → fetch("/led/on") → Flask led_on() 이 "ok" 반환
#   → JS 가 받은 "ok" 를 보고 <div id="result"> 에 "LED is running" 표시 (페이지 새로고침 없이)
#
# AJAX : 페이지 전체를 새로 고치지 않고 서버와 데이터를 주고받아 일부만 바꾸는 기법
# fetch(url, [options]) : AJAX 요청 API. options 없으면 GET
#
#   fetch("/led/on")                               // 서버의 /led/on 호출 → Promise 반환
#     .then(response => response.text())           // Response 객체에서 본문을 문자열로 (JSON 이면 .json())
#     .then(data => {                              // data = "ok" 또는 "fail"
#         console.log(data);
#         let result = document.querySelector("#result");   // id 가 result 인 요소
#         if (data == "ok") {
#             result.innerHTML = "<h1>LED is running</h1>";
#         } else {
#             result.innerHTML = "<h1>error</h1>";
#         }
#     });
#
# 화살표 함수
#   () => {문장}          매개변수 0개
#   x => {문장}           매개변수 1개 (괄호 생략 가능)   = (x) => {문장}
#   (x, y, z) => {문장}   매개변수 여러 개
#   x => 식               중괄호 없으면 자동 return    = x => {return 식;}  = function(x){ return 식; }
#
# CSS
#   선택자 { 속성1: 값1; 속성2: 값2; }
#   선택자 : 태그(body) / #id(#result, #main) / .class(.container, .button)
#   margin  : 바깥 여백(상 우 하 좌)  margin: 30px 10px 20px 50px    margin: 0 auto → 가운데 정렬
#   padding : 안쪽 여백(상 우 하 좌)
#   display: flex → 자식들을 가로로 나란히 (flex container / 자식 = flex item)
#   flex: 1       → flex-grow:1; flex-shrink:1; flex-basis:0  → 자식들이 같은 비율로 공간 나눔
#
# 강의 코드 주의점
#   except expression as identifier:  ← VSCode 자동완성 틀을 그대로 둔 것. 실제로 예외가 나면
#                                        expression 이 정의 안 돼서 NameError.
#   시험에선 except Exception as e:  또는  except:  로 쓰는 게 안전


# =============================================================================
# 6. homeLED — 딕셔너리로 LED 3개 제어 (Lec 8)
# =============================================================================
#
# 회로 : GPIO 23(빨강), 24(노랑), 25(초록) ─ 220Ω ─ LED ─ GND
#
# pins = {
#     23: {'name': 'RED LED',    'state': GPIO.LOW},
#     24: {'name': 'Yellow LED', 'state': GPIO.LOW},
#     25: {'name': 'Green LED',  'state': GPIO.LOW}
# }
#   for pin in pins:            ← 딕셔너리를 for 로 돌리면 키(23, 24, 25)가 나옴
#       GPIO.setup(pin, GPIO.OUT)
#       GPIO.output(pin, GPIO.LOW)
#
# @app.route("/")                  → 현재 상태 갱신 후 페이지 출력
#   for pin in pins:
#       pins[pin]['state'] = GPIO.input(pin)    ← 출력 핀도 input() 으로 현재 출력값(0/1)을 읽을 수 있음
#
# @app.route("/<changePin>/<action>")  → /23/on, /24/off ...
#   changePin = int(changePin)         ← URL 값은 문자열! 딕셔너리 키가 int 라서 변환 필수
#   deviceName = pins[changePin]['name']
#   if action == 'on':  GPIO.output(changePin, GPIO.HIGH)
#   if action == 'off': GPIO.output(changePin, GPIO.LOW)
#   pins[changePin]['state'] = GPIO.input(changePin)
#
# app.run(host="0.0.0.0", port=5000, debug=False)
#
# 렌더링 결과 (처음 접속 시) : 각 LED 마다 "The RED LED is currently off (켜기)" 링크 → /23/on


# =============================================================================
# 7. 공공데이터 API — today_forecast.py (기상청 초단기실황)
# =============================================================================
#
# import requests                       # HTTP 요청
# import json                           # JSON 문자열 ↔ 딕셔너리
# from urllib.parse import unquote      # URL 인코딩된 키 복원
# from pprint import pprint             # 딕셔너리 예쁘게 출력
#
# decoded_key = unquote(encoded_key)
#   인증키의 %2B → +, %2F → /, %3D → = 로 되돌림 (requests 가 다시 인코딩하므로 디코딩 키를 넘김)
#
# params = {'serviceKey': decoded_key, 'pageNo': '1', 'numOfRows': '1000', 'dataType': 'JSON',
#           'base_date': '20261116', 'base_time': '0600', 'nx': '63', 'ny': '110'}
#   nx, ny : 예보지점 격자 좌표 (엑셀 파일에서 지역 찾기)
#
# response = requests.get(url, params=params)
#   GET 방식으로 요청. params 딕셔너리가 자동으로 ?serviceKey=...&pageNo=1... 로 붙음
#   response.status_code : 200 이면 성공 (200~299 성공)
#   response.text        : 응답 본문(문자열)
#
# json.loads(문자열) → 딕셔너리        json.dumps(딕셔너리) → 문자열   ← 방향 헷갈리지 말기 (s = string)
#
# 응답 구조 꺼내기
#   r_dict["response"]["header"]["resultCode"]        → '00' 이면 정상
#   r_dict["response"]["body"]["items"]["item"]       → 리스트, 원소 하나가 {'category': 'T1H', 'obsrValue': '4.4', ...}
#
#   for item in r_item:
#       if item.get("category") == "T1H":     # T1H 기온, RN1 1시간 강수량, REH 습도, PTY 강수형태,
#           result = item                     # UUU 동서바람, VVV 남북바람, VEC 풍향, WSD 풍속
#           break
#   print("Temperature (C): " + str(result['obsrValue']))   ← 문자열 + 숫자는 안 되니 str()
#
# 강의 코드 주의점
#   if (status >= 200) or (status < 300):  → or 라서 항상 True.  의도는 and  (200 <= status < 300)


# =============================================================================
# 8. 프로세스 · cron · daemon — 터미널 명령어
# =============================================================================
#
# 프로그램 = 디스크에 저장된 실행 파일 / 프로세스 = 메모리에 올라가 CPU 가 실행 중인 프로그램
#
# foreground / background
#   $ python process.py            ← foreground (터미널 점유, Ctrl+C 로 종료)
#   $ python process.py &          ← background (뒤에서 실행, 터미널 계속 사용 가능)
#   $ nohup python process.py &    ← 터미널을 닫아도 계속 실행
#
# 프로세스 찾기 & 종료
#   $ ps -f                        ← 현재 터미널의 프로세스
#   $ ps -ef                       ← 모든 프로세스 (background 포함)
#   $ ps -ef | grep process.py     ← process.py 의 PID 찾기 (두 번째 열이 PID)
#   $ netstat -nlpt                ← 열린 포트와 PID (0.0.0.0:5000 ... 1833/python)
#   $ kill 1833                    ← 종료
#   $ kill -9 1833                 ← 강제 종료
#   ps 열 : UID 사용자, PID 프로세스ID, PPID 부모 PID, C CPU 사용률, STIME 시작시간, TTY 터미널, TIME CPU 시간, CMD 명령
#
# cron — 주기적으로 실행
#   $ crontab -e      예약 작업 편집     $ crontab -l   목록     $ crontab -r   삭제
#   $ crontab -u 사용자명 -e / -l / -r   (관리자가 다른 사용자 것 관리)
#
#   분 시 일 월 요일  명령어
#   │  │  │  │  └ 요일 0-6 (0 = 일요일, 6 = 토요일)
#   │  │  │  └ 월 1-12
#   │  │  └ 일 1-31
#   │  └ 시 0-23
#   └ 분 0-59
#
#   * * * * *        매 1분마다
#   15,45 * * * *    매시 15분, 45분
#   */10 * * * *     10분마다
#   0 2 * * *        매일 02:00
#   30 */6 * * *     6시간마다 (00:30, 06:30, 12:30, 18:30)
#   30 1-23/6 * * *  1시부터 6시간마다 (01:30, 07:30, 13:30, 19:30)
#   0 8 * * 1-5      평일 08:00
#   0 8 * * 0,6      주말 08:00
#   0 7 * * *        매일 아침 7시  (← "매일 7시에 LED 켜기" 같은 문제)
#
#   예) * * * * * python /home/pi/webapps/ch06/cron/led.py
#
# daemon — 부팅이 끝나면 background 로 시작되어 계속 도는 프로그램
#   1) 스크립트 첫 줄에 shebang :  #!/usr/bin/env python
#        → "python led2.py" 대신 "./led2.py" 로 실행 가능. env 가 $PATH 에서 python 을 찾아줌
#   2) 실행 권한 :  $ chmod +x led2.py   (또는 chmod 755 led2.py)
#   3) $ sudo nano /etc/rc.local  →  fi 와 exit 0 사이에 추가 (끝에 & 꼭!)
#          /home/kjsung/iot/lec07/daemon/led2.py &
#          exit 0
#   4) $ sudo chmod +x /etc/rc.local  →  $ sudo reboot
#   ※ crontab 에 같은 led 작업이 있으면 충돌하니 먼저 지운다
#
# 시작 설정 파일
#   /etc/rc.local     : 부팅 끝난 시점에 daemon 실행
#   /etc/profile      : 전체 사용자, 로그인 시          ~/.profile : 개별 사용자, 로그인 시
#   /etc/bash.bashrc  : 전체 사용자, 로그인/새 터미널    ~/.bashrc  : 개별 사용자, 로그인/새 터미널
#   로그인 시 순서    : /etc/profile → /etc/bash.bashrc → ~/.profile → ~/.bashrc
#   새 터미널 순서    : /etc/bash.bashrc → ~/.bashrc


# =============================================================================
# 9. 네트워크 · 원격접속 · 디버깅 (Lec 8) — 코딩 문제에선 "값"으로 나올 수 있는 것만
# =============================================================================
#
# 포트 번호 (16bit, 0~65535)
#   Well-known 0~1023   : 21 FTP, 22 SSH, 23 Telnet, 25 SMTP, 80 HTTP
#   Registered 1024~49151 : 1433 MSSQL, 3306 MySQL, 3389 원격접속, 8080 HTTP 대체
#   Dynamic 49152~65535
#   우리 실습 : Flask 5000, MQTT 1883, SSH 22
#
# IPv4 32bit (123.123.73.1) / IPv6 128bit (16진수 8부분)
# 공인 IP ↔ 사설 IP (공유기 192.168.0.1 이면 내부는 192.168.0.2 ~ 254)
# DNS  : 도메인 → 고정 IP   /  DDNS : 도메인 → 유동 IP (바뀌면 자동 갱신, 예: xxx.iptime.org)
#
# 고정 IP : $ sudo nano /etc/dhcpcd.conf  맨 끝에
#   interface wlan0                       ← 유선이면 eth0
#   static ip_address=192.168.0.5         ← RPi IP   ($ ifconfig 로 확인)
#   static routers=192.168.0.1            ← 공유기 IP ($ route 로 확인)
#   static domain_name_servers=8.8.8.8    ← 구글 DNS
#   → $ sudo reboot
#
# 포트포워딩 : 공인IP:외부포트 → 내부 사설IP:내부포트 로 연결
#   예) 외부 5000 → 192.168.0.40:5000  (TCP)   → 밖에서 http://공인IP:5000/ 로 RPi Flask 접속
# DMZ : 공인 IP 의 모든 포트 → 특정 사설 IP     슈퍼 DMZ(Twin IP) : 모든 포트 → 특정 MAC 주소
#
# SSH (22번) : $ ssh pi@192.168.0.5    (raspi-config → Interface Options → SSH → Yes)
# VSCode Remote-SSH : Connect to Host → pi@IP → Linux → 비밀번호 → File > Open Folder
#
# VSCode 디버깅 단축키
#   F5 디버깅 시작 / 다음 breakpoint     Ctrl+F5 디버깅 없이 실행
#   Shift+F5 디버깅 종료                  Ctrl+Shift+F5 재시작
#   F10 Step Over(다음 줄)   F11 Step Into(함수 안으로)   Shift+F11 Step Out(함수 밖으로)


# =============================================================================
# 10. NodeMCU — 아두이노 IDE, C 언어 (Lec 10)
# =============================================================================
#
# NodeMCU : WiFi 내장 MCU 보드 (ESP-12E 모듈 안에 ESP8266 SoC = CPU + RAM + WiFi 2.4GHz)
#   디지털 핀 D0~D8 (9개), 아날로그 입력 A0 (1개)
#   아두이노 IDE 에선 보드에 적힌 이름(D0, A0) 을 그대로 씀  (ESP8266 내부 번호와 다름)
#   보드 설정 : Tools > Board > esp8266 > NodeMCU 1.0 (ESP-12E Module),  Tools > Port > COM#
#   USB 드라이버 : CH340  (장치관리자에 USB-SERIAL CH340(COM#) 보이면 OK)
#   확인(✓) = 컴파일,  업로드(→) = NodeMCU 에 넣기 → 리셋 후 자동 실행,  시리얼 모니터 = Serial 출력 보기
#
# 파이썬(RPi.GPIO) ↔ 아두이노 C 대응표
#   GPIO.setup(pin, GPIO.OUT)      ↔  pinMode(pin, OUTPUT);
#   GPIO.setup(pin, GPIO.IN)       ↔  pinMode(pin, INPUT);
#   GPIO.output(pin, GPIO.HIGH)    ↔  digitalWrite(pin, HIGH);
#   GPIO.input(pin)                ↔  digitalRead(pin)
#   (MCP3008 readadc)              ↔  analogRead(A0)          ← NodeMCU 는 ADC 내장 (0~1023)
#   time.sleep(1)  (초!)           ↔  delay(1000);            ← 밀리초!
#   print(...)                     ↔  Serial.begin(115200);  Serial.println(...);
#   while True:                    ↔  void loop() { }        ← 자동 무한 반복
#   (파일 위쪽 초기 설정)           ↔  void setup() { }       ← 시작 시 한 번만
#
# C 문법 주의 : 문장 끝 ; 필수, 블록은 { }, 변수 타입 선언(int, char*), 문자 'a' vs 문자열 "a"
#
# [LED 깜빡이기 — Blink 수정]   회로: D0 ─ 220Ω ─ LED(+), LED(-) ─ GND
NODEMCU_BLINK = r'''
int led_pin = D0;                 // NodeMCU 의 디지털 핀 D0 에 LED 연결

void setup() {
  pinMode(led_pin, OUTPUT);       // D0 를 출력으로 설정
}

void loop() {
  digitalWrite(led_pin, HIGH);    // LED 켜기
  delay(2000);                    // 2초 대기 (ms 단위)
  digitalWrite(led_pin, LOW);     // LED 끄기
  delay(1000);                    // 1초 대기
}
'''
#
# [MQTT client — File > Examples > PubSubClient > mqtt_esp8266]
#   강의에서 바꾼 곳 : ssid, password, mqtt_server 3줄
#   동작 : "inTopic" 구독 → '1' 오면 내장 LED ON, '0' 오면 OFF
#          2초마다 "outTopic" 에 "hello world #숫자" 게시
#   주의 : BUILTIN_LED 는 active LOW → LOW 를 써야 켜짐!  (그래서 '1' 일 때 LOW)
#   라이브러리 : Sketch > Include Library > Manage Libraries > PubSubClient 설치
NODEMCU_MQTT = r'''
#include <ESP8266WiFi.h>
#include <PubSubClient.h>

const char* ssid = "100685_HOTSPOT";         // WiFi 이름 (2.4GHz 여야 함)
const char* password = "ad123456789!";       // WiFi 암호
const char* mqtt_server = "192.168.137.76";  // MQTT server(broker) = 라즈베리파이 IP

WiFiClient espClient;
PubSubClient client(espClient);
unsigned long lastMsg = 0;
#define MSG_BUFFER_SIZE (50)
char msg[MSG_BUFFER_SIZE];
int value = 0;

void setup_wifi() {                          // WiFi 연결
  delay(10);
  Serial.println();
  Serial.print("Connecting to ");
  Serial.println(ssid);
  WiFi.mode(WIFI_STA);
  WiFi.begin(ssid, password);
  while (WiFi.status() != WL_CONNECTED) {    // 연결될 때까지 대기
    delay(500);
    Serial.print(".");
  }
  randomSeed(micros());
  Serial.println("");
  Serial.println("WiFi connected");
  Serial.println("IP address: ");
  Serial.println(WiFi.localIP());
}

// 구독 중인 토픽에 메시지가 오면 자동 호출 (파이썬 GPIO callback 과 같은 개념)
void callback(char* topic, byte* payload, unsigned int length) {
  Serial.print("Message arrived [");
  Serial.print(topic);
  Serial.print("] ");
  for (int i = 0; i < length; i++) {
    Serial.print((char)payload[i]);
  }
  Serial.println();
  if ((char)payload[0] == '1') {             // 메시지 첫 글자가 '1' 이면
    digitalWrite(BUILTIN_LED, LOW);          //   LED ON  (active LOW)
  } else {                                   // 그 외 ('0')
    digitalWrite(BUILTIN_LED, HIGH);         //   LED OFF
  }
}

void reconnect() {                           // MQTT server 에 (재)접속
  while (!client.connected()) {
    Serial.print("Attempting MQTT connection...");
    String clientId = "ESP8266Client-";
    clientId += String(random(0xffff), HEX);
    if (client.connect(clientId.c_str())) {
      Serial.println("connected");
      client.publish("outTopic", "hello world");
      client.subscribe("inTopic");           // inTopic 구독
    } else {
      Serial.print("failed, rc=");
      Serial.print(client.state());
      Serial.println(" try again in 5 seconds");
      delay(5000);
    }
  }
}

void setup() {
  pinMode(BUILTIN_LED, OUTPUT);
  Serial.begin(115200);
  setup_wifi();
  client.setServer(mqtt_server, 1883);       // broker 주소, 포트 1883
  client.setCallback(callback);              // 메시지 수신 시 callback 호출
}

void loop() {
  if (!client.connected()) {
    reconnect();
  }
  client.loop();                             // 수신 메시지 처리 (계속 불러줘야 함)

  unsigned long now = millis();              // 부팅 후 경과 ms
  if (now - lastMsg > 2000) {                // 2초마다
    lastMsg = now;
    ++value;
    snprintf(msg, MSG_BUFFER_SIZE, "hello world #%ld", value);
    Serial.print("Publish message: ");
    Serial.println(msg);
    client.publish("outTopic", msg);         // outTopic 에 게시
  }
}
'''


# =============================================================================
# 11. MQTT (Lec 10)
# =============================================================================
#
# MQTT : IoT 용 저전력·경량 메시징 프로토콜.  기본 포트 1883
#   broker(server) 가 중계, client 는 topic 을 subscribe(구독) 하거나 topic 에 publish(게시)
#   → 누가 topic 에 publish 하면 그 topic 을 구독 중인 client 전부가 받음 (RSS·트위터와 비슷)
#   실습 구성 : RPi = broker(Mosquitto) + client,  NodeMCU = client,  스마트폰(MQTTool) = client
#
# Mosquitto (RPi 에 설치하는 broker) — 설치하면 daemon(background) 으로 자동 실행
#   $ sudo apt-get install mosquitto
#   $ sudo service mosquitto status / restart
#   $ sudo vi /etc/mosquitto/mosquitto.conf  → 끝에 추가
#        bind_address 0.0.0.0        ← 모든 IP 에서 접속 허용
#        allow_anonymous true        ← 외부 기기 익명 접속 허용
#   $ sudo ufw allow 1883            ← 방화벽 포트 열기
#   $ sudo service mosquitto restart
#
# Mosquitto client (터미널에서 테스트)
#   $ sudo apt-get install mosquitto-clients
#   $ mosquitto_sub -d -t testTopic                    ← 구독 (-d 디버그 메시지, -t 토픽)
#   $ mosquitto_pub -d -t testTopic -m "Hello world!"  ← 게시 (-m 메시지)  (새 터미널에서)
#   $ mosquitto_sub -d -t outTopic                     ← NodeMCU 가 보내는 hello world #N 보기
#   $ mosquitto_pub -d -t inTopic -m "1"               ← NodeMCU LED ON   ("0" 이면 OFF)
#   다른 기기의 broker 에 붙을 땐 -h IP 추가  예) mosquitto_pub -h 192.168.137.76 -t inTopic -m "1"
#
# paho-mqtt (파이썬 MQTT client)  — 가상환경에 pip install paho-mqtt
#   import paho.mqtt.client as mqtt
#
#   mqttc = mqtt.Client()                     : MQTT client 객체 생성
#       ※ 내 RPi(paho-mqtt 2.1.0)에서 mqtt.Client() 그대로 동작 확인 — DeprecationWarning 만 뜨고 정상.
#         경고 없애려면 mqtt.Client(mqtt.CallbackAPIVersion.VERSION1)
#   mqttc.connect('localhost', 1883, 60)      : broker 에 연결
#       인자 = (broker IP 또는 도메인, 포트, keepalive 초 — 이 시간 동안 아무것도 안 보내면 ping)
#       broker 가 같은 RPi 이므로 'localhost'
#   mqttc.loop_start()                        : 네트워크 처리 스레드를 background 로 시작 → 바로 다음 줄 실행됨
#   mqttc.loop_forever()                      : (참고) 여기서 계속 멈춰서 처리 → 구독 전용 프로그램에서 사용
#   mqttc.publish('inTopic', '1')             : 토픽에 메시지 게시
#   mqttc.subscribe('outTopic')               : (참고) 토픽 구독 — 받은 메시지는 on_message 콜백으로
#
#   구독 콜백 (강의 외 참고, 변형 문제 대비)
#     def on_connect(client, userdata, flags, rc):
#         client.subscribe("outTopic")
#     def on_message(client, userdata, msg):
#         print(msg.topic, msg.payload.decode())     ← payload 는 bytes → decode() 로 문자열
#     mqttc.on_connect = on_connect                  ← 괄호 없이 함수 이름만 대입
#     mqttc.on_message = on_message
#
# Flask + MQTT (py_mqtt_client.py) 의 흐름
#   브라우저 /LED/on → Flask action('on') → mqttc.publish('inTopic','1') → broker → NodeMCU callback → LED ON
#   순서 주의 : connect → loop_start → app.run   (app.run 은 멈춰 있으므로 맨 마지막!)


# =============================================================================
# 12. 가상환경 & 실행 명령어
# =============================================================================
#
#   $ mkdir Flask
#   $ cd Flask
#   $ python -m venv .venv            # 가상환경 생성
#   $ source .venv/bin/activate       # 활성화 → 프롬프트 앞에 (.venv)
#   (.venv) $ pip install paho-mqtt
#   (.venv) $ pip install RPi.GPIO    # 가상환경엔 RPi.GPIO 가 없으니 따로 설치
#   (.venv) $ pip install flask
#   (.venv) $ deactivate
#
#   매번 실행 :
#   $ cd Flask
#   $ source .venv/bin/activate
#   (.venv) $ python index.py         # 또는 VSCode 에서 F5 (인터프리터를 .venv 로 선택)
#   (.venv) $ deactivate
#
#   API 실습은 requests 필요 : (.venv) $ pip install requests
#
#   자주 막히는 것
#     ModuleNotFoundError: flask / paho     → activate 안 함
#     TemplateNotFound                      → templates 폴더 이름/위치 틀림 (실행 파일과 같은 위치)
#     Address already in use (5000)         → 이전 서버가 살아 있음 → ps -ef | grep python → kill PID
#     폰에서 접속 안 됨                       → host="0.0.0.0" 빠짐 / 같은 WiFi 아님 / IP 틀림
#     NodeMCU WiFi 연결 안 됨                → 핫스팟을 2.4GHz 로 설정


# =============================================================================
# 13. 예상 변형 문제 — 강의 코드를 조합/변형하면 이렇게 (강의자료에 그대로 있는 코드는 아님)
# =============================================================================
#
# 중간고사 범위(센서) + 기말 범위(Flask/MQTT) 를 합치는 문제가 나오기 쉬움.
# 아래 예제 함수 ex_v1 ~ ex_v6 으로 실제 코드가 있음.
#
#   V1. 쿼리스트링 파라미터 2개      : /led?pin=23&state=on
#   V2. 버튼 상태를 웹으로 확인      : /button → GPIO.input 읽어서 "pressed"/"released"
#   V3. PWM 밝기를 URL 로           : /bright/<duty> → p.ChangeDutyCycle(int(duty))
#   V4. 초음파 거리를 웹으로 반환    : /distance → "Distance : 12.3 cm"
#   V5. 가변저항(MCP3008) 값 반환    : /adc/<ch> → readadc(int(ch))
#   V6. 날씨 API 를 오늘 날짜로      : datetime.now().strftime("%Y%m%d")
#   V7. 날씨 버튼 페이지 (Lec10 퀴즈형) : / + /temp + /wind + /humi, fetch 로 #result 에 표시
#   V8. 센서 대시보드 (중간+기말 조합)  : / + /distance + /ldr + /led/<state>, fetch 버튼
#
# ── 실제 과거 출제 스타일 (RPi 의 07_quiz, 10_quiz, mid_term 코드 기준) ──────────
#
#   [Lec7 퀴즈]  초음파 거리 < 30cm → 빨간 LED PWM 1Hz 깜빡, 아니면 녹색 LED 깜빡
#   [중간 1]     조이스틱(MCP3008 CH0 SW, CH1 Y, CH2 X) 값 → OLED 출력, SW < 500 이면 "ON"
#   [중간 2]     버튼(GPIO15) 누르면 측정 on/off 토글 → LDR ≥ 500 빨강 깜빡 / 아니면 녹색 깜빡
#   [중간 3]     버튼 누를 때마다 초음파 거리 측정 → OLED 에 "Distance < 10cm" 등 표시
#   [Lec10 퀴즈] 날씨 API: 버튼 2개(기온/풍속) → fetch("/temp"), fetch("/wind") → #result
#                base_time 을 now 부터 10분씩 빼며 resultCode '00' 나올 때까지 재요청
#
#   → 패턴: "입력(센서/버튼/API) → 조건 판단 → 출력(LED/OLED/웹)" 을 2~3개 엮는다.
#     기말은 출력 자리에 '웹 페이지(fetch)' / 'MQTT publish' 가 들어갈 가능성이 큼.
#
#   자주 쓰는 조각 (손에 익히기)
#     버튼 토글     : on_off = False
#                     def button_callback(channel):
#                         global on_off              ← global 빠뜨리면 바깥 변수 안 바뀜
#                         on_off = not on_off
#                     GPIO.add_event_detect(15, GPIO.RISING, callback=button_callback, bouncetime=300)
#     PWM 깜빡      : p = GPIO.PWM(20, 1); p.start(0); p.ChangeDutyCycle(50)   (1Hz, 50% = 0.5초 켜짐)
#     최신 base_time: for minus in range(0, 60, 10):
#                         base = datetime.now() - timedelta(minutes=minus)
#                         base.strftime("%Y%m%d"), base.strftime("%H%M")
#     fetch 표시    : fetch("/temp").then(r => r.text()).then(data => {
#                         document.querySelector("#result").innerHTML = "<h1>" + data + "</h1>"; });
#
# 시험장 체크리스트
#   □ from flask import Flask, request, render_template  (쓰는 것만, 빠뜨리지 않게)
#   □ app = Flask(__name__)
#   □ GPIO.setmode / setup 은 뷰 함수 밖에서 한 번
#   □ 뷰 함수마다 return 문자열
#   □ URL 변수는 문자열 → int() 변환
#   □ 뷰 함수 이름 중복 X
#   □ if __name__ == "__main__": app.run(host="0.0.0.0")
#   □ 아두이노 : ; 빠짐없이, delay 는 ms, setup/loop


# =============================================================================
# HTML / CSS 원본 (예제 실행 시 templates/, static/ 에 자동 저장)
# =============================================================================

INDEX_HTML = r'''<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>HOME NETWORK</title>
    <link rel="stylesheet" href="{{ url_for('static', filename='style.css') }}">
</head>
<body>
    <div class="container">
        <div class="header">
            <h2>HOME IoT</h2>
        </div>
        <div class="main">
            <div>
                <button onclick="led_on()">LED ON</button>
            </div>
            <div>
                <button onclick="led_off()">LED OFF</button>
            </div>
        </div>
        <div id="result">
        </div>
    </div>
    <script>
        function led_on(){
            fetch("/led/on")
            .then(response => response.text())
            .then(data => {
                console.log(data);
                let result = document.querySelector("#result");
                if(data == "ok"){
                    result.innerHTML = "<h1>LED is running</h1>";
                }else{
                    result.innerHTML = "<h1>error</h1>";
                }
            });
        }
        function led_off(){
            fetch("/led/off")
            .then(response => response.text())
            .then(data => {
                console.log(data);
                let result = document.querySelector("#result");
                if(data == "ok"){
                    result.innerHTML = "<h1>LED is stopping</h1>";
                }else{
                    result.innerHTML = "<h1>error</h1>";
                }
            });
        }
    </script>
</body>
</html>
'''

STYLE_CSS = r'''body {
    background-color: antiquewhite;
}
.container {                 /* 위아래 0, 좌우 auto → 가운데 정렬 */
    width: 700px;
    margin: 0 auto;
    text-align: center;
}
.main {                      /* 자식 div 들을 가로로 나란히 */
    display: flex;
}
.main div {                  /* 자식들이 공간을 1:1 로 나눔 */
    flex: 1;
}
.main div button {
    background-color: rgb(192, 114, 114);
    width: 150px;
    height: 80px;
    border-radius: 10px;
}
'''

# Lec 8 — <style> 태그와 버튼을 넣은 버전 (기본 버전은 버튼 대신 <a> 링크만 있음)
HOMELED_HTML = r'''<!DOCTYPE html>
<html lang='ko'>
<head>
    <meta charset="UTF-8">
    <title>GPIO TEST</title>
    <style>
        body {font-size:120%;}
        #main {display: table; margin: auto; padding: 0 10px 0 10px;}
        .button {padding: 5px 5px 5px 5px; width: 100%; font-size: 120%;}
        #but1 {background-color: mistyrose;}
        #but2 {background-color: honeydew;}
    </style>
</head>
<body>
    <div id="main">
        <h2>웹서버 GPIO 제어</h2>
        {% for pin in pins %}
        <p>The {{ pins[pin].name }}
            {% if pins[pin].state == True %}
            <a href="/{{pin}}/off"><button id='but1'>끄기</button></a>
            {% else %}
            <a href="/{{pin}}/on"><button id='but2'>켜기</button></a>
            {% endif %}
        </p>
        {% endfor %}
    </div>
</body>
</html>
'''

# Lec 10 — Flask + MQTT
MAIN_HTML = r'''<!DOCTYPE html>
<html lang="ko">
<head>
    <meta charset="UTF-8">
    <title>MQTT TEST</title>
</head>
<body>
    <h1>MQTT 메세지로 NodeMCU LED 제어</h1>
    {% if led.state == "ON" %}
    {{led.name}} is currently on (<a href="/LED/off">LED 끄기</a>)
    {% else %}
    {{led.name}} is currently off (<a href="/LED/on">LED 켜기</a>)
    {% endif %}
    <br>
    {% if message %}
    <h2>{{ message }}</h2>
    {% endif %}
</body>
</html>
'''


# V7 — 날씨 버튼 페이지 (Lec10 퀴즈 index.html 에 습도 버튼 하나 추가)
WEATHER_HTML = r'''<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>WEATHER</title>
    <link rel="stylesheet" href="{{ url_for('static', filename='style.css') }}">
</head>
<body>
    <div class="container">
        <div class="header">
            <h2>Current Weather</h2>
        </div>
        <div class="main">
            <div><button onclick="get_data('/temp')">Get Temperature</button></div>
            <div><button onclick="get_data('/wind')">Get Wind Speed</button></div>
            <div><button onclick="get_data('/humi')">Get Humidity</button></div>
        </div>
        <div id="result">
        </div>
    </div>
    <script>
        // 퀴즈 답안은 버튼마다 함수를 따로 만들었음 (get_temper, get_wind_speed) → 그것도 정답
        function get_data(path) {
            fetch(path)
                .then(response => response.text())
                .then(data => {
                    console.log(data);
                    let result = document.querySelector("#result");
                    result.innerHTML = "<h1>" + data + "</h1>";
                });
        }
    </script>
</body>
</html>
'''

# V8 — 센서 대시보드
SENSOR_HTML = r'''<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>SENSOR</title>
    <link rel="stylesheet" href="{{ url_for('static', filename='style.css') }}">
</head>
<body>
    <div class="container">
        <div class="header">
            <h2>HOME SENSOR</h2>
        </div>
        <div class="main">
            <div><button onclick="get_data('/distance')">Distance</button></div>
            <div><button onclick="get_data('/ldr')">Light</button></div>
            <div><button onclick="get_data('/led/on')">LED ON</button></div>
            <div><button onclick="get_data('/led/off')">LED OFF</button></div>
        </div>
        <div id="result">
        </div>
    </div>
    <script>
        function get_data(path) {
            fetch(path)
                .then(response => response.text())
                .then(data => {
                    document.querySelector("#result").innerHTML = "<h1>" + data + "</h1>";
                });
        }
    </script>
</body>
</html>
'''


def _make_templates():
    """이 파일 옆에 templates/, static/ 폴더를 만들고 HTML/CSS 저장"""
    import os
    base = os.path.dirname(os.path.abspath(__file__))
    files = {
        os.path.join("templates", "index.html"): INDEX_HTML,
        os.path.join("templates", "homeLED.html"): HOMELED_HTML,
        os.path.join("templates", "main.html"): MAIN_HTML,
        os.path.join("templates", "weather.html"): WEATHER_HTML,
        os.path.join("templates", "sensor.html"): SENSOR_HTML,
        os.path.join("static", "style.css"): STYLE_CSS,
    }
    for rel, text in files.items():
        path = os.path.join(base, rel)
        os.makedirs(os.path.dirname(path), exist_ok=True)
        with open(path, "w", encoding="utf-8") as f:
            f.write(text)


# =============================================================================
# 14. 실습별 예제 함수 (RPi 에서 실행 → 번호 선택, 종료는 Ctrl+C)
#     강의 코드와 최대한 똑같이 썼다. 다른 점은 함수 안에 들어간 것뿐.
# =============================================================================

def ex_hello():
    """[Lec7] Hello World + 고정/동적 라우팅  |  /, /led/on, /led/off, /user/<name>"""
    from flask import Flask

    app = Flask(__name__)

    @app.route("/")
    def helloworld():
        return "Hello World"

    @app.route("/led/on")
    def led_on():
        return "LED ON"

    @app.route("/led/off")
    def led_off():
        return "LED OFF"

    @app.route('/user/<name>')
    def index(name):
        return "<h1>Hello World, {}!</h1>".format(name)

    app.run(host="0.0.0.0")


def ex_led_fixed():
    """[Lec7] 고정 URL 로 LED  |  GPIO4, /led/on, /led/off, /gpio/cleanup"""
    from flask import Flask
    import RPi.GPIO as GPIO

    app = Flask(__name__)

    LED = 4
    GPIO.setmode(GPIO.BCM)
    GPIO.setup(LED, GPIO.OUT, initial=GPIO.LOW)

    @app.route("/")
    def helloworld():
        return "Hello World"

    @app.route("/led/on")
    def led_on():
        GPIO.output(LED, GPIO.HIGH)
        return "LED ON"

    @app.route("/led/off")
    def led_off():
        GPIO.output(LED, GPIO.LOW)
        return "LED OFF"

    @app.route("/gpio/cleanup")
    def gpio_cleanup():
        GPIO.cleanup()
        return "GPIO CLEANUP"

    app.run(host="0.0.0.0")


def ex_led_bracket():
    """[Lec7] 동적 라우팅 LED  |  GPIO4, /led/<state>"""
    from flask import Flask
    import RPi.GPIO as GPIO

    app = Flask(__name__)

    LED = 4
    GPIO.setmode(GPIO.BCM)
    GPIO.setup(LED, GPIO.OUT, initial=GPIO.LOW)

    @app.route("/")
    def helloworld():
        return "Hello World"

    @app.route("/led/<state>")
    def led(state):
        if state == "on":
            GPIO.output(LED, GPIO.HIGH)
            return "LED ON"
        else:
            GPIO.output(LED, GPIO.LOW)
            return "LED OFF"

    @app.route("/gpio/cleanup")
    def gpio_cleanup():
        GPIO.cleanup()
        return "GPIO CLEANUP"

    app.run(host="0.0.0.0")


def ex_led_query_error():
    """[Lec7] 쿼리스트링 + 에러 처리  |  GPIO4, /led?state=on"""
    from flask import Flask, request
    import RPi.GPIO as GPIO

    app = Flask(__name__)

    LED = 4
    GPIO.setmode(GPIO.BCM)
    GPIO.setup(LED, GPIO.OUT, initial=GPIO.LOW)

    @app.route("/")
    def helloworld():
        return "Hello World"

    @app.route("/led")
    def led():
        state = request.args.get("state", "error")   # state 가 없으면 "error"
        if state == "on":
            GPIO.output(LED, GPIO.HIGH)
        elif state == "off":
            GPIO.output(LED, GPIO.LOW)
        elif state == "error":
            return "Query string 'state' is not sent"
        else:
            return "Wrong query string is sent"
        return "LED " + state

    @app.route("/gpio/cleanup")
    def gpio_cleanup():
        GPIO.cleanup()
        return "GPIO CLEANUP"

    app.run(host="0.0.0.0")


def ex_index_fetch():
    """[Lec7] HTML 버튼 + fetch 로 LED  |  GPIO4, templates/index.html, static/style.css"""
    from flask import Flask, request
    from flask import render_template
    import RPi.GPIO as GPIO

    _make_templates()
    LED = 4
    app = Flask(__name__)
    GPIO.setmode(GPIO.BCM)
    GPIO.setup(LED, GPIO.OUT, initial=GPIO.LOW)

    @app.route("/")
    def home():
        return render_template("index.html")

    @app.route("/led/on")
    def led_on():
        try:
            GPIO.output(LED, GPIO.HIGH)
            return "ok"
        except Exception:                 # 강의: except expression as identifier:
            return "fail"

    @app.route("/led/off")
    def led_off():
        try:
            GPIO.output(LED, GPIO.LOW)
            return "ok"
        except Exception:
            return "fail"

    app.run(host="0.0.0.0")


def ex_process():
    """[Lec7] process.py — & 로 background 실행, ps/netstat/kill 연습용  |  /led/<state>"""
    from flask import Flask
    import RPi.GPIO as GPIO

    app = Flask(__name__)

    LED = 4
    GPIO.setmode(GPIO.BCM)
    GPIO.setup(LED, GPIO.OUT, initial=GPIO.LOW)

    @app.route("/led/<state>")
    def led(state):
        if (state == "on"):
            GPIO.output(LED, GPIO.HIGH)
            return "LED ON"
        elif (state == "off"):
            GPIO.output(LED, GPIO.LOW)
            return "LED OFF"
        else:
            return "error"

    app.run(host="0.0.0.0")


def ex_cron_led():
    """[Lec7] led.py / led2.py — LED 5번 1초 간격 on/off (cron, daemon 에 등록하는 그 코드)"""
    import RPi.GPIO as GPIO
    import time

    LED = 4
    GPIO.setmode(GPIO.BCM)
    GPIO.setup(LED, GPIO.OUT, initial=GPIO.LOW)

    try:
        num = 0
        while (True):
            time.sleep(1)
            GPIO.output(LED, GPIO.HIGH)
            time.sleep(1)
            GPIO.output(LED, GPIO.LOW)
            num = num + 1
            if (num == 5):
                GPIO.cleanup()
                break
    except KeyboardInterrupt:
        GPIO.cleanup()


def ex_forecast(service_key=None):
    """[Lec7] today_forecast.py — 기상청 초단기실황 기온(T1H)  |  pip install requests 필요"""
    import requests
    import json
    from urllib.parse import unquote
    from pprint import pprint

    url = 'https://apis.data.go.kr/1360000/VilageFcstInfoService_2.0/getUltraSrtNcst'

    # 공공데이터포털에서 받은 일반 인증키(Encoding). 강의자료 p60 에 교수님 키 예시 있음
    encoded_key = service_key or input("일반 인증키(Encoding) 입력: ").strip()
    decoded_key = unquote(encoded_key)                        # 일반 인증키(Decoding)

    params = {'serviceKey': decoded_key, 'pageNo': '1', 'numOfRows': '1000', 'dataType': 'JSON',
              'base_date': '20261116', 'base_time': '0600', 'nx': '63', 'ny': '110'}

    response = requests.get(url, params=params)               # GET 방식으로 요청

    if 200 <= response.status_code < 300:                     # 강의: (>= 200) or (< 300)  → and 가 맞음
        r_dict = json.loads(response.text)                    # JSON 문자열 → 딕셔너리
        pprint(r_dict)

        r_resultcode = r_dict["response"]["header"]['resultCode']
        r_item = r_dict["response"]["body"]["items"]["item"]

        if r_resultcode == '00':
            for item in r_item:
                if (item.get("category") == "T1H"):           # 기온
                    result = item
                    break

            print(result)
            print("===================================================")
            print("Forecast date (YYMMDD): " + result['baseDate'])
            print("Forecast time (hhmm): " + result['baseTime'])
            print("Temperature (C): " + str(result['obsrValue']))
            print("===================================================")


def ex_homeled():
    """[Lec8] homeLED.py — LED 3개 웹 제어  |  GPIO 23/24/25, /<changePin>/<action>"""
    import RPi.GPIO as GPIO
    from flask import Flask, render_template, request

    _make_templates()
    app = Flask(__name__)

    GPIO.setwarnings(False)
    GPIO.setmode(GPIO.BCM)

    pins = {
        23: {'name': 'RED LED', 'state': GPIO.LOW},
        24: {'name': 'Yellow LED', 'state': GPIO.LOW},
        25: {'name': 'Green LED', 'state': GPIO.LOW}
    }

    for pin in pins:
        GPIO.setup(pin, GPIO.OUT)
        GPIO.output(pin, GPIO.LOW)

    @app.route("/")
    def main():
        for pin in pins:
            pins[pin]['state'] = GPIO.input(pin)
        templateData = {'pins': pins}
        return render_template('homeLED.html', **templateData)

    @app.route("/<changePin>/<action>")
    def action(changePin, action):
        changePin = int(changePin)
        deviceName = pins[changePin]['name']
        if action == 'on':
            GPIO.output(changePin, GPIO.HIGH)
        if action == 'off':
            GPIO.output(changePin, GPIO.LOW)
        pins[changePin]['state'] = GPIO.input(changePin)
        templateData = {'pins': pins}
        return render_template('homeLED.html', **templateData)

    app.run(host="0.0.0.0", port=5000, debug=False)


def ex_flask_mqtt():
    """[Lec10] py_mqtt_client.py — 웹으로 NodeMCU LED  |  broker=localhost:1883, /LED/<action>"""
    import paho.mqtt.client as mqtt
    from flask import Flask, render_template, request

    _make_templates()
    mqttc = mqtt.Client()                     # 2.x 에서 에러나면 mqtt.Client(mqtt.CallbackAPIVersion.VERSION1)
    app = Flask(__name__)
    message = 'NodeMCU LED on'
    led = {'name': 'NodeMCU LED pin', 'state': 'ON'}

    @app.route('/')
    def main():
        mqttc.publish('inTopic', '1')         # inTopic 에 "1" 게시 → NodeMCU LED ON
        templateData = {'message': message, 'led': led}
        return render_template('main.html', **templateData)

    @app.route('/LED/<action>')
    def action(action):
        if action == 'on':
            mqttc.publish('inTopic', '1')
            led['state'] = 'ON'
            message = 'NodeMCU LED on'
        if action == 'off':
            mqttc.publish('inTopic', '0')     # inTopic 에 "0" 게시 → NodeMCU LED OFF
            led['state'] = 'OFF'
            message = 'NodeMCU LED off'
        templateData = {'message': message, 'led': led}   # on/off 외 값이면 message 미정의 에러 (강의 코드 그대로)
        return render_template('main.html', **templateData)

    mqttc.connect('localhost', 1883, 60)      # broker 연결 (IP, 포트, keepalive)
    mqttc.loop_start()                        # MQTT client 실행 (background)
    app.run(host='0.0.0.0', debug=False)      # Flask 실행 (여기서 멈춰 있음 → 맨 마지막)


def ex_mqtt_subscribe():
    """[참고] 파이썬으로 outTopic 구독 — mosquitto_sub -t outTopic 과 같은 일"""
    import paho.mqtt.client as mqtt

    def on_connect(client, userdata, flags, rc):
        print("connected, rc =", rc)
        client.subscribe("outTopic")

    def on_message(client, userdata, msg):
        print(msg.topic, msg.payload.decode())

    mqttc = mqtt.Client()
    mqttc.on_connect = on_connect
    mqttc.on_message = on_message
    mqttc.connect('localhost', 1883, 60)
    try:
        mqttc.loop_forever()
    except KeyboardInterrupt:
        mqttc.disconnect()


# ---------------------------------------------------------------- 예상 변형 ----

def ex_v1_query_two():
    """[V1] 쿼리스트링 2개  |  /led?pin=23&state=on  (GPIO 23/24/25)"""
    from flask import Flask, request
    import RPi.GPIO as GPIO

    app = Flask(__name__)
    pins = [23, 24, 25]
    GPIO.setwarnings(False)
    GPIO.setmode(GPIO.BCM)
    for pin in pins:
        GPIO.setup(pin, GPIO.OUT, initial=GPIO.LOW)

    @app.route("/led")
    def led():
        pin = request.args.get("pin", "error")
        state = request.args.get("state", "error")
        if pin == "error" or state == "error":
            return "Query string is not sent"
        pin = int(pin)                         # 문자열 → 정수
        if pin not in pins:
            return "Wrong pin"
        if state == "on":
            GPIO.output(pin, GPIO.HIGH)
        elif state == "off":
            GPIO.output(pin, GPIO.LOW)
        else:
            return "Wrong state"
        return "LED {} {}".format(pin, state)

    try:
        app.run(host="0.0.0.0")
    finally:
        GPIO.cleanup()


def ex_v2_button():
    """[V2] 버튼 상태 웹으로  |  GPIO15 버튼(pull-down), /button"""
    from flask import Flask
    import RPi.GPIO as GPIO

    app = Flask(__name__)
    button_pin = 15
    GPIO.setwarnings(False)
    GPIO.setmode(GPIO.BCM)
    GPIO.setup(button_pin, GPIO.IN, pull_up_down=GPIO.PUD_DOWN)

    @app.route("/button")
    def button():
        if GPIO.input(button_pin) == GPIO.HIGH:
            return "Button pressed"
        else:
            return "Button released"

    try:
        app.run(host="0.0.0.0")
    finally:
        GPIO.cleanup()


def ex_v3_pwm():
    """[V3] PWM 밝기 URL 로  |  GPIO18, 50Hz, /bright/<duty>  (0~100)"""
    from flask import Flask
    import RPi.GPIO as GPIO

    app = Flask(__name__)
    led_pin = 18
    GPIO.setwarnings(False)
    GPIO.setmode(GPIO.BCM)
    GPIO.setup(led_pin, GPIO.OUT)
    p = GPIO.PWM(led_pin, 50)
    p.start(0)

    @app.route("/bright/<duty>")
    def bright(duty):
        duty = int(duty)
        if duty < 0 or duty > 100:
            return "duty must be 0~100"
        p.ChangeDutyCycle(duty)
        return "Duty cycle = %d" % duty

    try:
        app.run(host="0.0.0.0")
    finally:
        p.stop()
        GPIO.cleanup()


def ex_v4_distance():
    """[V4] 초음파 거리 웹으로  |  TRIG GPIO23, ECHO GPIO24, /distance"""
    from flask import Flask
    import RPi.GPIO as GPIO
    import time

    app = Flask(__name__)
    TRIG = 23
    ECHO = 24
    GPIO.setwarnings(False)
    GPIO.setmode(GPIO.BCM)
    GPIO.setup(TRIG, GPIO.OUT)
    GPIO.setup(ECHO, GPIO.IN)
    GPIO.output(TRIG, False)
    time.sleep(2)

    def get_distance():
        GPIO.output(TRIG, True)
        time.sleep(0.00001)
        GPIO.output(TRIG, False)
        start = stop = time.time()
        timeout = time.time() + 0.1                  # 센서가 응답 없으면 웹 요청이 영원히 멈춤 → 0.1초 제한
        while GPIO.input(ECHO) == False and time.time() < timeout:
            start = time.time()
        while GPIO.input(ECHO) == True and time.time() < timeout:
            stop = time.time()
        if time.time() >= timeout:
            return -1
        return (stop - start) * 34000 / 2

    @app.route("/distance")
    def distance():
        d = get_distance()
        if d < 0:
            return "sensor error"
        return "Distance : %.1f cm" % d

    try:
        app.run(host="0.0.0.0")
    finally:
        GPIO.cleanup()


def ex_v5_adc():
    """[V5] MCP3008 값 웹으로  |  /adc/<ch>  (가변저항 CH0)"""
    from flask import Flask
    import spidev

    app = Flask(__name__)
    spi = spidev.SpiDev()
    spi.open(0, 0)
    spi.max_speed_hz = 100000

    def readadc(adcnum):
        if adcnum > 7 or adcnum < 0:
            return -1
        r = spi.xfer2([1, (8 + adcnum) << 4, 0])
        data = ((r[1] & 3) << 8) + r[2]
        return data

    @app.route("/adc/<ch>")
    def adc(ch):
        value = readadc(int(ch))
        if value == -1:
            return "channel must be 0~7"
        return "CH{} Value: {} ({:.2f} V)".format(ch, value, value * 3.3 / 1023)

    app.run(host="0.0.0.0")


def ex_v6_forecast_today():
    """[V6] 오늘 날짜/시각으로 base_date, base_time 만들기 (API 요청 직전 코드만)"""
    from datetime import datetime, timedelta

    now = datetime.now()
    if now.minute < 40:                        # 초단기실황은 매시 정각 자료가 약 40분 이후 제공
        now = now - timedelta(hours=1)
    base_date = now.strftime("%Y%m%d")         # 예) 20261206
    base_time = now.strftime("%H00")           # 예) 1400
    print("base_date =", base_date, " base_time =", base_time)
    return base_date, base_time


def ex_v7_weather_buttons(service_key=None):
    """[V7] Lec10 퀴즈형 날씨 페이지  |  / + /temp /wind /humi, templates/weather.html"""
    from flask import Flask, render_template
    import requests
    import json
    from urllib.parse import unquote
    from datetime import datetime, timedelta

    _make_templates()
    url = 'https://apis.data.go.kr/1360000/VilageFcstInfoService_2.0/getUltraSrtNcst'
    encoded_key = service_key or input("일반 인증키(Encoding) 입력: ").strip()
    decoded_key = unquote(encoded_key)

    app = Flask(__name__)

    def get_latest_items():
        # 자료가 아직 안 올라온 시각이면 resultCode 가 '00' 이 아님 → 10분씩 과거로 가며 재시도
        now = datetime.now()
        for minus in range(0, 60, 10):
            base = now - timedelta(minutes=minus)
            params = {'serviceKey': decoded_key, 'pageNo': '1', 'numOfRows': '1000',
                      'dataType': 'JSON', 'base_date': base.strftime("%Y%m%d"),
                      'base_time': base.strftime("%H%M"), 'nx': '63', 'ny': '110'}
            response = requests.get(url, params=params)
            if 200 <= response.status_code < 300:
                r_dict = json.loads(response.text)
                if r_dict['response']['header']['resultCode'] == '00':
                    return r_dict["response"]["body"]["items"]["item"]
        return []

    def find(category):
        for item in get_latest_items():
            if item.get("category") == category:
                return item
        return None                                  # 못 찾으면 None → 아래에서 "fail"

    @app.route("/")
    def home():
        return render_template("weather.html")

    @app.route("/temp")
    def temp():
        r = find("T1H")
        if r is None:
            return "fail"
        return f"Date:{r['baseDate']}, Time:{r['baseTime']}, Temperature (C):{r['obsrValue']}"

    @app.route("/wind")
    def wind():
        r = find("WSD")
        if r is None:
            return "fail"
        return f"Date:{r['baseDate']}, Time:{r['baseTime']}, Wind Speed (m/s):{r['obsrValue']}"

    @app.route("/humi")
    def humi():
        r = find("REH")
        if r is None:
            return "fail"
        return f"Date:{r['baseDate']}, Time:{r['baseTime']}, Humidity (%):{r['obsrValue']}"

    app.run(host="0.0.0.0")


def ex_v8_sensor_dashboard():
    """[V8] 센서 대시보드  |  TRIG23 ECHO24, LDR=MCP3008 CH0, LED GPIO20, templates/sensor.html"""
    from flask import Flask, render_template
    import RPi.GPIO as GPIO
    import spidev
    import time

    _make_templates()
    app = Flask(__name__)

    TRIG = 23
    ECHO = 24
    LED = 20
    ldr_channel = 0

    GPIO.setwarnings(False)
    GPIO.setmode(GPIO.BCM)
    GPIO.setup(TRIG, GPIO.OUT)
    GPIO.setup(ECHO, GPIO.IN)
    GPIO.setup(LED, GPIO.OUT, initial=GPIO.LOW)
    GPIO.output(TRIG, False)

    spi = spidev.SpiDev()
    spi.open(0, 0)
    spi.max_speed_hz = 100000

    def readadc(adcnum):
        if adcnum > 7 or adcnum < 0:
            return -1
        r = spi.xfer2([1, (8 + adcnum) << 4, 0])
        return ((r[1] & 3) << 8) + r[2]

    def get_distance():
        GPIO.output(TRIG, True)
        time.sleep(0.00001)
        GPIO.output(TRIG, False)
        start = stop = time.time()                   # 루프가 안 돌 때 NameError 방지
        timeout = time.time() + 0.1                  # 센서 미연결 시 웹이 멈추지 않게
        while GPIO.input(ECHO) == False and time.time() < timeout:
            start = time.time()
        while GPIO.input(ECHO) == True and time.time() < timeout:
            stop = time.time()
        if time.time() >= timeout:                   # 시간 초과 = 센서 응답 없음
            return -1
        return (stop - start) * 34300 / 2

    @app.route("/")
    def home():
        return render_template("sensor.html")

    @app.route("/distance")
    def distance():
        d = get_distance()
        if d < 0:
            return "sensor error"
        if d < 10:
            return "Distance : %.1f cm (Too close!)" % d
        return "Distance : %.1f cm" % d

    @app.route("/ldr")
    def ldr():
        value = readadc(ldr_channel)
        state = "Dark" if value >= 500 else "Bright"   # 중간고사 기준값 500 (회로에 따라 반대일 수 있음)
        return "LDR Value: %d (%s)" % (value, state)

    @app.route("/led/<state>")
    def led(state):
        if state == "on":
            GPIO.output(LED, GPIO.HIGH)
            return "LED ON"
        elif state == "off":
            GPIO.output(LED, GPIO.LOW)
            return "LED OFF"
        return "error"

    try:
        app.run(host="0.0.0.0")
    finally:
        spi.close()
        GPIO.cleanup()


EXAMPLES = [
    ("Hello World + 라우팅",      ex_hello),
    ("LED 고정 URL",              ex_led_fixed),
    ("LED 동적 라우팅",           ex_led_bracket),
    ("LED 쿼리스트링+에러처리",    ex_led_query_error),
    ("HTML 버튼 + fetch",         ex_index_fetch),
    ("process.py",                ex_process),
    ("cron/daemon led.py",        ex_cron_led),
    ("공공데이터 기온",           ex_forecast),
    ("homeLED (LED 3개)",         ex_homeled),
    ("Flask + MQTT",              ex_flask_mqtt),
    ("MQTT 구독 (참고)",          ex_mqtt_subscribe),
    ("V1 쿼리스트링 2개",         ex_v1_query_two),
    ("V2 버튼 상태 웹",           ex_v2_button),
    ("V3 PWM 밝기 URL",           ex_v3_pwm),
    ("V4 초음파 거리 웹",         ex_v4_distance),
    ("V5 MCP3008 값 웹",          ex_v5_adc),
    ("V6 오늘 날짜 base_date",    ex_v6_forecast_today),
    ("V7 날씨 버튼 페이지",       ex_v7_weather_buttons),
    ("V8 센서 대시보드",          ex_v8_sensor_dashboard),
]


if __name__ == "__main__":
    for i, (name, fn) in enumerate(EXAMPLES, 1):
        print("%2d. %-24s %s" % (i, name, fn.__doc__.split("|")[-1].strip()))
    choice = input("실행할 번호 (Ctrl+C 로 종료): ")
    EXAMPLES[int(choice) - 1][1]()
````
