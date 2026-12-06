#-*-coding:utf-8-*-
# =====================================================================
#  00_INDEX.py  ─  시험 때 제일 먼저 여는 파일   (cat ~/final/00_INDEX.py | less)
#  실행 파일 아님. 주석만 있음.
# =====================================================================
#
# ── 0. 찾는 법 (터미널만으로) ─────────────────────────────────────────
#   cd ~/final
#   cat 00_INDEX.py | less                  ← 이 파일 (q 로 나가기, /단어 로 검색)
#   head -n 6 */*.py                        ← 모든 파일의 기능/핀/URL/키워드 한눈에
#   head -n 6 07_arduino/*/*.ino            ← 아두이노 전부
#   grep -rl "초음파" .                      ← 단어 들어간 파일 목록
#   grep -rn "add_event_detect" .           ← 단어가 있는 줄 + 줄번호
#   grep -n "^# ──" snippets.py             ← snippets.py 조각 목록
#   sed -n '40,80p' 파일.py                  ← 40~80줄만 보기
#
# ── 1. 실행 / 복사 ──────────────────────────────────────────────────
#   ~/final/py 03_flask_sensor/03_distance_web.py      ← 모든 모듈 다 있는 파이썬 (OLED venv)
#   (같은 것)  ~/OLED/.venv/bin/python 파일.py
#   종료: Ctrl+C       백그라운드: ~/final/py 파일.py &   →  ps -ef | grep py  →  kill PID
#
#   [답안 만들 때는 복사해서 고치기 — 원본은 건드리지 말 것]
#   mkdir -p ~/answer && cd ~/answer
#   cp ~/final/10_sensor/08_ultrasonic.py q1.py
#   cp -r ~/final/03_flask_sensor/templates ~/final/03_flask_sensor/static .   ← HTML 쓰는 Flask 면 폴더째!
#   nano q1.py
#   ⚠ render_template 은 "py 파일 옆의 templates/" 를 찾음 → py 와 templates 를 같은 폴더에
#
# ── 2. 테스트 명령 ──────────────────────────────────────────────────
#   curl localhost:5000/                  curl "localhost:5000/led?state=on"   (? & 있으면 따옴표!)
#   hostname -I                           ← 내 IP (브라우저 / NodeMCU mqtt_server 에 넣기)
#   sudo netstat -tnlp | grep 5000        ← 5000 포트 누가 잡고 있나 (Address already in use 일 때)
#   pkill -f 파일명.py                     ← 이전 실행 죽이기
#   mosquitto_sub -h localhost -t outTopic          ← 구독 (창 하나 따로)
#   mosquitto_sub -t '#' -v                         ← 모든 토픽 + 토픽 이름까지
#   mosquitto_pub -h localhost -t inTopic -m 1      ← 게시
#   sudo systemctl status mosquitto                 ← 브로커 살아있나
#   crontab -e  /  sudo nano /etc/rc.local          ← 자동 실행 (06_process_cron/ 참고)
#   ls /dev/i2c*                                    ← I2C 켜져 있나 (OLED 안 되면 No I2C device at 0x3c = 배선 확인)
#   pinout                                          ← 핀 번호표
#
# ── 3. 문제 키워드 → 파일 ───────────────────────────────────────────
#  [GPIO 기본]
#   LED 깜빡 / 1Hz / n번 반복 ........... 10_sensor/01_led_blink.py  (BOARD 모드: 02_led_blink_board.py)
#   버튼 눌림 확인 (while 폴링) ......... 10_sensor/03_btn_polling.py
#   버튼 누를 때마다 토글 / callback .... 10_sensor/04_btn_callback.py   ★ global 필수
#   LED 밝기 / PWM / 듀티비 ............. 10_sensor/05_pwm_led.py
#   부저 / 음계 / 주파수 ................ 10_sensor/06_pwm_buzzer.py
#   서보 / 각도 ......................... 10_sensor/07_pwm_servo.py
#   초음파 / 거리 / cm .................. 10_sensor/08_ultrasonic.py
#   PIR / 인체 감지 ..................... 10_sensor/09_pir.py
#   가변저항 / MCP3008 / ADC ............ 10_sensor/10_mcp3008_pot.py
#   조도 / LDR / 밝기 센서 .............. 10_sensor/11_ldr.py
#   조이스틱 X Y SW ..................... 10_sensor/12_joystick.py
#   OLED 에 센서 값 ..................... 10_sensor/13_oled_joystick.py
#   OLED 에 글자만 / oled_show 함수 ..... 10_sensor/14_oled_text.py
#
#  [기출 — 조합 문제는 여기부터 보기]
#   거리 < 30cm 빨강 / 아니면 녹색 깜빡 . 20_past_exam/lec07_quiz_distance_led.py
#   조이스틱 → OLED, SW ON .............. 20_past_exam/mid1_joystick_oled.py
#   버튼 토글 + LDR ≥ 500 LED 깜빡 ...... 20_past_exam/mid2_button_ldr_led.py
#   버튼 → 거리 측정 → OLED < 10cm ...... 20_past_exam/mid3_button_distance_oled.py
#   날씨 버튼(기온/풍속) 웹 ............. 20_past_exam/lec10_quiz/   (폴더째 cp -r)
#
#  [Flask 기본]
#   Hello / 라우팅 / <name> ............. 01_flask_basic/01_hello.py
#   /led/on, /led/off 고정 URL .......... 01_flask_basic/02_led_fixed.py
#   /led/<state> 동적 ................... 01_flask_basic/03_led_dynamic.py
#   ?state=on 쿼리스트링 ................ 01_flask_basic/04_led_query.py
#   ?pin=&state= 두 개 .................. 01_flask_basic/05_query_two.py
#
#  [Flask + HTML]
#   버튼 → fetch → 결과 표시 ............ 02_flask_html/01_index_fetch.py  (+ templates/index.html, static/style.css)
#   LED 여러 개 표 / Jinja for .......... 02_flask_html/02_homeLED.py      (+ templates/homeLED.html)
#
#  [Flask + 센서]
#   버튼 상태 웹 ........................ 03_flask_sensor/01_button_web.py
#   PWM 밝기 웹 /pwm/<duty> ............. 03_flask_sensor/02_pwm_web.py
#   거리 웹 /distance ................... 03_flask_sensor/03_distance_web.py
#   ADC(LDR/가변저항) 웹 ................ 03_flask_sensor/04_adc_web.py
#   버튼 여러 개 대시보드 (거리/조도/LED) 03_flask_sensor/05_sensor_dashboard.py  (+ sensor.html)
#   물리 버튼 토글 + 웹 상태 ............ 03_flask_sensor/06_button_toggle_web.py
#   웹 → OLED 글자 / 스레드로 OLED 갱신 . 03_flask_sensor/07_oled_web.py
#
#  [MQTT]  (RPi = 브로커 mosquitto, localhost:1883)
#   웹 /LED/on → NodeMCU LED ............ 04_mqtt/01_flask_mqtt.py   (+ main.html)  ★ 강의 원본
#   구독해서 출력 (sub) ................. 04_mqtt/02_mqtt_sub.py
#   한 번 게시 (pub) .................... 04_mqtt/03_mqtt_pub.py
#   RPi 버튼 → NodeMCU LED .............. 04_mqtt/04_button_to_nodemcu.py
#   NodeMCU 센서값 → RPi 웹 ............. 04_mqtt/05_mqtt_sub_web.py
#   NodeMCU 버튼 → RPi LED .............. 04_mqtt/06_mqtt_sub_led.py
#
#  [아두이노 NodeMCU]  (.ino 는 같은 이름 폴더 안에 있어야 열림)
#   Blink ............................... 07_arduino/01_blink/
#   MQTT 강의 예제 (inTopic/outTopic) ... 07_arduino/02_mqtt_esp8266/   ★ 강의 원본
#   버튼 → LED 토글 ..................... 07_arduino/03_button_led/
#   A0 아날로그 읽기 .................... 07_arduino/04_analog_a0/
#   A0 값 → sensor 토픽 ................. 07_arduino/05_mqtt_a0_publish/     ↔ 04_mqtt/05_mqtt_sub_web.py
#   버튼 → button 토픽 .................. 07_arduino/06_mqtt_button_publish/ ↔ 04_mqtt/06_mqtt_sub_led.py
#   "on"/"off" 문자열로 LED ............. 07_arduino/07_mqtt_led_onoff/
#
#  [API]
#   기상청 기온 한 번 출력 .............. 05_api/01_today_forecast.py
#   base_date / base_time 만들기 ........ 05_api/02_base_time.py
#   기온/풍속/습도 버튼 웹 .............. 05_api/03_weather_buttons.py  (+ weather.html)
#   API 키 ............................. grep -rn "encoded_key" ~/final/05_api   (Pi 에는 이미 채워져 있음)
#
#  [프로세스 / 자동실행]
#   & 백그라운드 / ps / kill ............ 06_process_cron/01_process.py
#   cron / rc.local LED ................. 06_process_cron/02_cron_led.py
#
#  [조각 코드]  함수 하나만 필요할 때 → snippets.py  (grep -n "^# ──" snippets.py)
#
# ── 4. 자주 하는 실수 ───────────────────────────────────────────────
#   callback 안에서 바꾸는 변수 → global 선언 안 하면 UnboundLocalError
#   GPIO.cleanup() 안 하고 끝냄 → 다음 실행 때 경고 (GPIO.setwarnings(False) 로 무시 가능)
#   BCM / BOARD 섞어 씀 → 핀 번호 틀림 (강의는 거의 BCM)
#   초음파 while 루프에 timeout 없음 → 센서 빠지면 무한 대기 (08_ultrasonic 참고)
#   Flask 두 번 실행 → Address already in use → pkill -f 파일명
#   while True 안에 sleep 없이 continue → CPU 100% (mid2 메모 참고)
#   아두이노 delay 는 ms (1초 = 1000),  내장 LED 는 LOW 가 켜짐
#   MQTT 토픽 이름 대소문자 다르면 안 받음 (inTopic ≠ intopic)
# =====================================================================
