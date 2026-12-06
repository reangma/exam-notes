#-*-coding:utf-8-*-
"""
임베디드 IoT 프로그래밍 — 주요 함수 의미 & 사용법 정리 (1~7주차, 중간고사 범위)

구성
  0. 공통 뼈대 (try / except / global / format)
  1. RPi.GPIO 기본      : setwarnings, setmode, setup, output, input, cleanup
  2. 이벤트 처리         : add_event_detect (RISING, callback, bouncetime)
  3. PWM               : GPIO.PWM, start, ChangeDutyCycle, ChangeFrequency, stop
  4. time              : sleep, time
  5. SPI / MCP3008     : spidev.SpiDev, open, max_speed_hz, xfer2, readadc()
  6. 비트 연산          : <<, &, |, ^, ~
  7. I2C / OLED        : busio.I2C, SSD1306_I2C, fill, image, show, PIL(Image, ImageDraw, ImageFont)
  8. 가상환경 & 실행 명령어 : SPI / OLED 설치·실행 (Lec 6 업데이트본 기준)
  9. 실습별 예제 함수    : 이 파일을 RPi에서 실행하면 번호로 골라 돌려볼 수 있음

※ 아무 PC에서나 열어볼 수 있도록 RPi 전용 모듈은 각 예제 함수 안에서 import 한다.
  (시험/실습 코드에서는 평소처럼 파일 맨 위에 import 하면 된다)
"""


# =============================================================================
# 0. 공통 뼈대 — 모든 실습 코드가 이 모양
# =============================================================================
#
#   #-*-coding:utf-8-*-          ← 맨 첫 줄. 한글 주석/문자열을 쓰려면 필요
#   import RPi.GPIO as GPIO      ← RPi.GPIO 모듈을 GPIO 라는 짧은 이름으로 사용
#   import time
#
#   GPIO.setwarnings(False)
#   GPIO.setmode(GPIO.BCM)
#   GPIO.setup(...)
#
#   try:
#       while True:              ← 센서/LED는 보통 무한 반복
#           ...
#   except KeyboardInterrupt:    ← Ctrl+C 를 누르면 이 예외가 발생 → 여기로 빠져나옴
#       pass
#
#   GPIO.cleanup()               ← 무한루프를 빠져나온 뒤 반드시 정리
#
# [try / except KeyboardInterrupt]
#   의미 : Ctrl+C 로 프로그램을 멈출 때 에러로 죽지 않고 정리 코드(cleanup)까지 실행되게 함
#   주의 : 이게 없으면 Ctrl+C 시 cleanup() 이 실행되지 않고 핀 설정이 남아버림
#
# [global 변수명]
#   의미 : 함수 안에서 "바깥(전역) 변수"를 수정하겠다는 선언
#   언제 : callback 함수 안에서 light_on 같은 상태 변수를 바꿀 때 (실습 3)
#   주의 : 빼먹으면 UnboundLocalError (함수 안에서 새 지역변수로 취급됨)
#
# [문자열 포맷]
#   "Distance : %.1f cm" % (distance)           → 소수점 1자리   (실습 7)
#   "POT Value: %d" % (pot_value)               → 정수            (실습 9)
#   "X : {}, Y: {}".format(x, y)                 → 순서대로 채움   (실습 11)
#   'X-axis = {0:0.2f}'.format(v)                → 0번째 값을 소수점 2자리 (실습 12)


# =============================================================================
# 1. RPi.GPIO 기본 함수
# =============================================================================
#
# GPIO.setwarnings(False)
#   의미 : "이 핀은 이미 사용 중" 같은 불필요한 warning 메시지를 끔
#   사용 : setmode 전에 한 번
#
# GPIO.setmode(모드)
#   의미 : 핀 번호를 어떤 기준으로 부를지 정함
#   인자 : GPIO.BOARD → 보드에 찍힌 물리 핀 번호 (1~40)       예) LED = 8  (3강 첫 LED 예제)
#          GPIO.BCM   → 칩이 정한 GPIO 번호 (GPIO4, GPIO18…)  예) led_pin = 4 (5강 실습 전부)
#   주의 : 같은 선이라도 모드에 따라 번호가 다름!  물리 7번 핀 = GPIO4
#
# GPIO.setup(channel, 방향, [initial=], [pull_up_down=])
#   의미 : 해당 핀을 입력으로 쓸지 출력으로 쓸지 설정
#   인자 :
#     channel          : 핀 번호 (setmode 기준)
#     GPIO.OUT         : 출력 핀 (LED, 부저, 서보, 초음파 TRIG)
#     GPIO.IN          : 입력 핀 (버튼, PIR, 초음파 ECHO)
#     initial=GPIO.LOW : 출력 핀의 시작값 지정 (선택)
#     pull_up_down=GPIO.PUD_DOWN : 내부 pull-down 저항 → 안 누르면 0, 누르면 1
#     pull_up_down=GPIO.PUD_UP   : 내부 pull-up 저항   → 안 누르면 1, 누르면 0
#   왜 pull 저항? : 버튼을 안 눌렀을 때 핀이 0도 1도 아닌 floating(부유) 상태가 되는 것을 막음
#                   RPi는 내부에 내장 → 따로 저항을 달 필요 없음 (아두이노는 외부 저항 필요)
#   예   :
#     GPIO.setup(4, GPIO.OUT)
#     GPIO.setup(8, GPIO.OUT, initial=GPIO.LOW)
#     GPIO.setup(15, GPIO.IN, pull_up_down=GPIO.PUD_DOWN)
#
# GPIO.output(channel, 값)
#   의미 : 출력 핀에 전압을 내보냄
#   값   : 1 / True / GPIO.HIGH → 3.3V      0 / False / GPIO.LOW → 0V   (셋 다 같은 뜻)
#   예   : GPIO.output(4, 1)   # LED 켜기
#          GPIO.output(4, 0)   # LED 끄기
#   주의 : setup(…, GPIO.OUT) 을 먼저 해야 함
#
# GPIO.input(channel)
#   의미 : 입력 핀의 현재 전압을 읽음
#   반환 : 1(3.3V, HIGH) 또는 0(0V, LOW)
#   예   : if GPIO.input(15) == GPIO.HIGH: print("Button pushed!")
#   활용 : polling 방식 = while 문 안에서 계속 input() 으로 상태를 확인하는 방식
#
# GPIO.cleanup()
#   의미 : 사용한 GPIO 핀 설정을 초기화하고 리소스를 반환
#   목적 : 중복 사용, 핀 쇼트 등 하드웨어적 문제 방지   ← 시험 단골
#   사용 : 프로그램 맨 끝에 한 번 (try/except 바깥 또는 except 안)
#
# 상수 정리
#   GPIO.HIGH = 1 = True = 3.3V        GPIO.LOW = 0 = False = 0V
#   GPIO.RISING  : 0 → 1 로 바뀌는 순간 (버튼 누를 때, pull-down 기준)


# =============================================================================
# 2. 이벤트 처리 — GPIO.add_event_detect
# =============================================================================
#
# GPIO.add_event_detect(channel, 엣지, callback=함수, bouncetime=ms)
#   의미 : 핀의 값이 바뀌는 "순간"을 감지하면 지정한 함수를 자동으로 호출 (event handling 방식)
#   인자 :
#     channel     : 감시할 입력 핀
#     GPIO.RISING : 0V → 3.3V 로 올라가는 순간을 감지
#     callback=f  : 이벤트 발생 시 실행할 함수 이름 (괄호 없이! f() 가 아니라 f)
#     bouncetime  : 버튼 bouncing 무시 시간(ms). 300이면 한 번 감지 후 0.3초 동안 다시 감지 안 함
#   callback 함수 모양 :
#     def button_callback(channel):   ← 매개변수 channel 이 반드시 하나 있어야 함 (어느 핀인지 전달됨)
#         global light_on
#         ...
#   주의 :
#     - 등록 후 프로그램이 끝나버리면 감지가 안 되므로 while 1: time.sleep(0.1) 로 붙잡아 둠
#     - bouncing = 버튼이 눌리는 순간 전압이 순간적으로 불규칙하게 튀는 현상
#
# Polling vs Event
#   Polling : 주기적으로 계속 상태를 확인 (while + input)         → 단순하지만 CPU 계속 사용
#   Event   : 이벤트가 생겼을 때만 callback 실행 (add_event_detect) → 놓칠 걱정 적음


# =============================================================================
# 3. PWM (Pulse Width Modulation)
# =============================================================================
#
# 개념
#   주파수(Hz)  : 1초에 on/off 주기가 몇 번 반복되는지
#   duty cycle : 한 주기 중 on(3.3V) 인 시간의 비율(%) → 클수록 LED 밝고 모터 빠름
#
# p = GPIO.PWM(channel, frequency)
#   의미 : 해당 핀에 PWM 객체(인스턴스)를 만듦. 아직 신호는 안 나감
#   인자 : channel = 핀 (실습은 항상 GPIO18), frequency = 주파수(Hz)
#   예   : p = GPIO.PWM(18, 50)    # LED, 서보 → 50Hz
#          p = GPIO.PWM(18, 100)   # 부저 → 100Hz 로 시작
#   주의 : GPIO.setup(18, GPIO.OUT) 을 먼저 해야 함
#
# p.start(dc)
#   의미 : 초기 duty cycle 로 PWM 신호 출력 시작
#   예   : p.start(0)   # LED/서보 — 꺼진 상태로 시작
#          p.start(10)  # 부저 — duty 10 으로 시작
#
# p.ChangeDutyCycle(dc)
#   의미 : duty cycle 변경 (0.0 ~ 100.0)
#   용도 : LED 밝기, 서보 각도
#   서보 : 0° = 2.5   90° = 7.5   180° = 12.5    ← 외우기
#
# p.ChangeFrequency(freq)
#   의미 : 주파수 변경
#   용도 : passive 부저의 음 높이  (도 262, 레 294, 미 330, 파 349, 솔 392, 라 440, 시 493, 도 523)
#   주의 : 음 높이는 duty 가 아니라 frequency 로 바꾼다
#
# p.stop()
#   의미 : PWM 출력 종료. cleanup() 전에 호출
#
# 정리표
#   용도      | 주파수     | 바꾸는 것
#   LED 밝기  | 50Hz      | ChangeDutyCycle
#   서보 각도  | 50Hz      | ChangeDutyCycle (2.5 / 7.5 / 12.5)
#   부저 음   | 100Hz 시작 | ChangeFrequency


# =============================================================================
# 4. time 모듈
# =============================================================================
#
# time.sleep(초)
#   의미 : 지정한 초만큼 프로그램을 멈춤 (실수 가능)
#   예   : time.sleep(1)         # 1초
#          time.sleep(0.1)       # 0.1초 (polling 주기)
#          time.sleep(0.00001)   # 10μs (초음파 TRIG 펄스)
#
# time.time()
#   의미 : 1970-01-01 00:00:00 이후 흐른 시간을 초(실수)로 반환
#   용도 : 두 시점의 차이로 걸린 시간 측정 → 초음파 거리 계산
#          check_time = stop - start
#          distance   = check_time * 34000 / 2      # 34000 = 음속(cm/s), /2 = 왕복이므로


# =============================================================================
# 5. SPI / MCP3008 — spidev
# =============================================================================
#
# 왜 필요?
#   RPi GPIO 는 디지털(0/1)만 읽을 수 있음 → 가변저항, 조도센서, 조이스틱 같은 아날로그 값은
#   MCP3008(ADC 칩)이 0~1023 숫자로 바꿔서 SPI 로 보내줌 (10bit, 채널 CH0~CH7)
#
# import spidev
#   설치 : sudo apt-get install python3-spidev   또는 가상환경에서 pip3 install spidev
#   사전 : sudo raspi-config → Interface Options → SPI → Yes → 재부팅
#
# spi = spidev.SpiDev()
#   의미 : SPI 통신 객체(인스턴스) 생성
#
# spi.open(bus, device)
#   의미 : SPI 통신 시작
#   인자 : spi.open(0, 0) → SPI 버스 0번, CE0(GPIO8) 에 연결된 장치
#
# spi.max_speed_hz = 100000
#   의미 : SPI 통신 속도(클럭) 설정. 함수가 아니라 속성에 값을 대입하는 것
#
# r = spi.xfer2([바이트1, 바이트2, 바이트3])
#   의미 : 리스트의 바이트들을 MOSI 로 보내면서, 동시에 MISO 로 같은 개수의 바이트를 받아 리스트로 반환
#   readadc 에서 보내는 3바이트:
#     1                  : 시작 비트(start bit)
#     (8 + adcnum) << 4  : 싱글엔드 모드(8) + 채널 번호를 상위 4비트로 → "몇 번 채널 읽어줘"
#     0                  : 결과를 받아오기 위한 빈 바이트(dummy)
#   받는 3바이트:
#     r[0] : 무시
#     r[1] : 하위 2비트만 의미 있음 → ADC 값의 상위 2비트
#     r[2] : 8비트 전부 → ADC 값의 하위 8비트
#
# readadc(adcnum)  ← 실습 9~12에 토씨 하나 안 바뀌고 똑같이 등장. 외우기!
#
#   def readadc(adcnum):
#       if adcnum > 7 or adcnum < 0:              # 채널은 0~7 만 존재
#           return -1                             # 잘못된 채널이면 -1
#       r = spi.xfer2([1, (8 + adcnum) << 4, 0])  # 3바이트 송수신
#       data = ((r[1] & 3) << 8) + r[2]           # r[1] 하위 2비트를 8칸 올리고 r[2] 를 더함 → 10비트
#       return data                               # 0 ~ 1023
#
#   예 : r[1] = 0b00000010, r[2] = 0b11010001 이면
#        (0b10 << 8) + 0b11010001 = 0b10_11010001 = 721
#
# 변환 공식 (VREF = 3.3V)
#   디지털 값  = (아날로그 전압 / 3.3) × 1023
#   아날로그 전압 = (디지털 값 × 3.3) / 1023
#
# 배선 핵심 : MISO(GPIO9) ↔ DOUT,  MOSI(GPIO10) ↔ DIN,  SCLK(GPIO11) ↔ CLK,  CE0(GPIO8) ↔ CS


# =============================================================================
# 6. 비트 연산 (readadc 이해용)
# =============================================================================
#
#   a << n : 왼쪽으로 n칸 이동 (= a × 2ⁿ)        3 << 2   = 12   (0b11 → 0b1100)
#   a >> n : 오른쪽으로 n칸 이동 (= a // 2ⁿ)
#   a & b  : AND, 둘 다 1인 자리만 1             13 & 9   = 9    (1101 & 1001 = 1001)
#   a | b  : OR,  하나라도 1이면 1               13 | 9   = 13   (1101 | 1001 = 1101)
#   a ^ b  : XOR, 서로 다르면 1                  13 ^ 9   = 4    (1101 ^ 1001 = 0100)
#   ~a     : NOT                               ~13      = -14
#   bin(x) : 2진수 문자열로                      bin(12)  = '0b1100'
#
#   x & 3  : 3 = 0b11 이므로 "하위 2비트만 남기기" (마스킹)


# =============================================================================
# 7. I2C / OLED (SSD1306, 128×64)
# =============================================================================
#
# 사전 준비
#   sudo raspi-config → Interface Options → I2C → Yes → 재부팅
#   ls /dev/i2c*      → /dev/i2c-1 있는지 확인
#   i2cdetect -y 1    → OLED 주소 0x3c 가 보이면 연결 OK
#   라이브러리 설치(가상환경)는 8번 섹션 참고
#   배선 : SDA(GPIO2) ↔ SDA,  SCL(GPIO3) ↔ SCK,  3.3V ↔ VDD,  GND ↔ GND
#
# import 모음
#   import adafruit_ssd1306                        # OLED 드라이버
#   import busio                                   # I2C 통신
#   from board import SCL, SDA                     # I2C 핀 이름
#   from PIL import Image, ImageDraw, ImageFont    # 그림/글자 그리기 (pillow)
#
# i2c = busio.I2C(SCL, SDA)
#   의미 : SCL·SDA 핀으로 I2C 통신 인터페이스 생성
#
# display = adafruit_ssd1306.SSD1306_I2C(128, 64, i2c)
#   의미 : 가로 128 × 세로 64 픽셀 OLED 객체 생성
#   참고 : 128×32 모듈이면 SSD1306_I2C(128, 32, i2c, addr=0x3C) 처럼 크기·주소를 직접 지정
#
# display.fill(0)     : 화면 전체를 0(검정, 꺼짐)으로 채움 → 화면 지우기
# display.show()      : 지금까지 바꾼 내용을 실제 화면에 반영  ← 이걸 호출해야 보임!
# display.image(img)  : PIL 로 그린 이미지를 OLED 버퍼에 넘김 (그다음 show())
# display.width / display.height : 해상도 (128, 64)
#
# image = Image.new('1', (width, height))
#   의미 : 빈 이미지(도화지) 생성. '1' = 1비트 흑백 모드
#
# draw = ImageDraw.Draw(image)
#   의미 : image 위에 그림을 그릴 펜 객체
#
# draw.rectangle((x0, y0, x1, y1), outline=0, fill=0)
#   의미 : 사각형 그리기. 화면 크기만큼 fill=0 으로 그리면 = 도화지 지우기
#
# draw.text((x, y), "문자열", font=font, fill=255)
#   의미 : (x, y) 위치(왼쪽 위 기준)에 글자 쓰기. fill=255 흰색(켜짐), 0 검정
#   예   : 줄 간격 8픽셀 → y, y+8, y+16
#
# font = ImageFont.load_default()
#   의미 : 기본 폰트 불러오기
#
# 그리기 순서 (외우기)
#   Image.new → ImageDraw.Draw → draw.rectangle(지우기) → draw.text → display.image(image) → display.show()
#
# 주의 : 실습 코드는 루프 안에서 사각형으로 지우지 않아 글자가 겹칠 수 있음.
#        값이 계속 바뀌면 루프 안 draw.text 전에 draw.rectangle((0,0,width,height), outline=0, fill=0) 추가.


# =============================================================================
# 8. 가상환경(venv) & 실행 명령어 — 터미널에서 치는 것
# =============================================================================
#
# 가상환경이란?
#   프로젝트 폴더 안에 "나만의 파이썬 + 라이브러리 공간(.venv)"을 따로 만드는 것.
#   최신 Raspberry Pi OS 는 시스템 파이썬에 pip install 을 막아두기 때문에
#   spidev / adafruit-ssd1306 / pillow 같은 외부 라이브러리는 가상환경에 설치해서 쓴다.
#
# 언제 가상환경이 필요?
#   필요 없음 : LED, 버튼, PWM(LED/부저/서보), 초음파, PIR  → RPi.GPIO 는 OS 에 기본 설치
#   필요     : MCP3008(가변저항·LDR·조이스틱) → spidev   (또는 sudo apt-get install python3-spidev 로 전역 설치)
#   필요     : OLED 디스플레이 → adafruit-circuitpython-ssd1306, pillow, spidev
#
# (Lec 6 업데이트본 p59, p76~81 기준)
#
# ── (0) 최초 1회: 인터페이스 켜기 ──────────────────────────────
#   $ sudo raspi-config        → 3 Interface Options → SPI → Yes → OK → Finish   (MCP3008 용)
#                              → 3 Interface Options → I2C → Yes → OK → Finish   (OLED 용)
#   $ sudo reboot
#   $ ls /dev/i2c*             # I2C 켜졌는지 확인 → /dev/i2c-1 이 보이면 OK
#
# ── (A) SPI 실습 (가변저항·LDR·조이스틱) ─────────────────────────
#   방법 1. 전역 설치 (가상환경 없이, 모든 사용자 사용 가능)
#     $ sudo apt-get install python3-spidev
#     $ python MCP_3008.py
#
#   방법 2. 가상환경에 설치  — 최초 1회
#     $ mkdir SPI
#     $ cd SPI
#     $ python3 -m venv .venv                 # 가상환경 생성 (.venv 폴더가 생김)
#     $ source .venv/bin/activate             # 가상환경 활성화 → 프롬프트 앞에 (.venv) 표시
#     (.venv) $ pip3 install spidev           # 가상환경에 spidev 설치
#     (.venv) $ deactivate                    # 가상환경 비활성화
#
#   방법 2. 가상환경에서 실행  — 매번
#     $ cd SPI
#     $ source .venv/bin/activate
#     (.venv) $ python MCP_3008.py
#     (.venv) $ deactivate
#
# ── (B) OLED 디스플레이 실습 — 최초 1회 설치 ★업데이트된 부분 ─────
#   $ sudo apt-get update
#   $ sudo apt-get install -y swig liblgpio-dev python3-lgpio python3-dev python3-pip python3-venv
#                                             # ↑ 새로 추가됨: OLED 라이브러리 빌드/GPIO 접근에 필요한 시스템 패키지
#   $ mkdir OLED
#   $ cd OLED
#   $ python3 -m venv .venv                   # 가상환경 생성
#   $ source .venv/bin/activate               # 가상환경 활성화
#   (.venv) $ pip3 install adafruit-blinka adafruit-circuitpython-ssd1306
#                                             # ↑ adafruit-blinka 새로 추가됨: board, busio 모듈을 제공하는 패키지
#   (.venv) $ pip3 install spidev             # 조이스틱 값을 MCP3008 로 읽어야 하니 같이 설치
#   (.venv) $ pip3 install pillow             # PIL (Image, ImageDraw, ImageFont)
#   (.venv) $ deactivate
#
#   설치 패키지 ↔ 코드의 import 대응
#     adafruit-blinka                → from board import SCL, SDA  /  import busio
#     adafruit-circuitpython-ssd1306 → import adafruit_ssd1306
#     spidev                         → import spidev
#     pillow                         → from PIL import Image, ImageDraw, ImageFont
#
# ── (B) OLED 디스플레이 실습 — 매번 실행 ─────────────────────────
#   $ i2cdetect -y 1                          # OLED 주소 0x3c 가 보이면 연결 OK
#   $ cd OLED                                 # 가상환경을 만든 그 폴더로
#   $ source .venv/bin/activate               # 가상환경 활성화  ← 안 하면 ModuleNotFoundError
#   (.venv) $ python OLED_MCP3008_joystick.py # 실행, 멈출 땐 Ctrl+C
#   (.venv) $ deactivate                      # 가상환경 비활성화
#
# ── 자주 막히는 것 ──────────────────────────────────────────────
#   ModuleNotFoundError: No module named 'adafruit_ssd1306' / 'board'
#       → source .venv/bin/activate 안 했거나, 다른 폴더에서 실행함
#       → 'board' 만 없다면 adafruit-blinka 설치를 빼먹은 것
#   error: externally-managed-environment
#       → 가상환경 밖에서 pip3 install 함. 먼저 activate
#   pip install 중 빌드 에러(swig / lgpio 관련) → (B)의 apt-get install 줄을 먼저 실행
#   i2cdetect 에 0x3c 안 보임 → I2C 비활성화 / SDA·SCL 배선 확인
#   /dev/spidev0.0 없음        → SPI 비활성화 (raspi-config 후 reboot)
#   VSCode 에서 F5 로 돌릴 때  → 명령 팔레트 "Python: Select Interpreter" 에서 .venv 선택


# =============================================================================
# 9. 실습별 예제 함수 (RPi 에서 실행 → 번호 선택)
# =============================================================================

def ex_led_blink():
    """[실습 1] LED 1초 간격 10번 깜빡  |  GPIO4 ─ 1kΩ ─ LED ─ GND"""
    import RPi.GPIO as GPIO
    import time

    led_pin = 4
    GPIO.setwarnings(False)
    GPIO.setmode(GPIO.BCM)
    GPIO.setup(led_pin, GPIO.OUT)

    for i in range(10):
        GPIO.output(led_pin, 1)
        time.sleep(1)
        GPIO.output(led_pin, 0)
        time.sleep(1)

    GPIO.cleanup()


def ex_button_polling():
    """[실습 2] 버튼 polling  |  GPIO15 ─ 버튼 ─ 3.3V, 내부 pull-down"""
    import RPi.GPIO as GPIO
    import time

    button_pin = 15
    GPIO.setwarnings(False)
    GPIO.setmode(GPIO.BCM)
    GPIO.setup(button_pin, GPIO.IN, pull_up_down=GPIO.PUD_DOWN)

    try:
        while 1:
            if GPIO.input(button_pin) == GPIO.HIGH:
                print("Button pushed!")
            time.sleep(0.1)
    except KeyboardInterrupt:
        pass

    GPIO.cleanup()


def ex_button_callback():
    """[실습 3] 버튼 누를 때마다 LED 토글 (event)  |  버튼 GPIO15, LED GPIO4"""
    import RPi.GPIO as GPIO
    import time

    button_pin = 15
    led_pin = 4
    GPIO.setwarnings(False)
    GPIO.setmode(GPIO.BCM)
    GPIO.setup(button_pin, GPIO.IN, pull_up_down=GPIO.PUD_DOWN)
    GPIO.setup(led_pin, GPIO.OUT)

    state = {"light_on": False}     # 원본은 전역변수 + global. 여기선 함수 안이라 dict 로 대신함

    def button_callback(channel):
        if state["light_on"] == False:
            GPIO.output(led_pin, 1)
            print("LED ON!")
        else:
            GPIO.output(led_pin, 0)
            print("LED OFF!")
        state["light_on"] = not state["light_on"]

    GPIO.add_event_detect(button_pin, GPIO.RISING,
                          callback=button_callback, bouncetime=300)

    try:
        while 1:
            time.sleep(0.1)
    except KeyboardInterrupt:
        pass

    GPIO.cleanup()


def ex_pwm_led():
    """[실습 4] LED 밝아졌다 어두워졌다  |  GPIO18, 50Hz, duty 0→100→0"""
    import RPi.GPIO as GPIO
    import time

    led_pin = 18
    GPIO.setwarnings(False)
    GPIO.setmode(GPIO.BCM)
    GPIO.setup(led_pin, GPIO.OUT)

    p = GPIO.PWM(led_pin, 50)
    p.start(0)

    try:
        while 1:
            for dc in range(0, 101, 5):
                p.ChangeDutyCycle(dc)
                time.sleep(0.1)
            for dc in range(100, -1, -5):
                p.ChangeDutyCycle(dc)
                time.sleep(0.1)
    except KeyboardInterrupt:
        pass

    p.stop()
    GPIO.cleanup()


def ex_pwm_buzzer():
    """[실습 5] 도레미파솔라시도  |  GPIO18, 100Hz 시작, ChangeFrequency"""
    import RPi.GPIO as GPIO
    import time

    bz_pin = 18
    GPIO.setwarnings(False)
    GPIO.setmode(GPIO.BCM)
    GPIO.setup(bz_pin, GPIO.OUT)

    p = GPIO.PWM(bz_pin, 100)
    Frq = [262, 294, 330, 349, 392, 440, 493, 523]
    speed = 0.5
    p.start(10)

    try:
        while 1:
            for fr in Frq:
                p.ChangeFrequency(fr)
                time.sleep(speed)
    except KeyboardInterrupt:
        pass

    p.stop()
    GPIO.cleanup()


def ex_pwm_servo():
    """[실습 6] 서보 90° → 180° → 0°  |  GPIO18, 50Hz, duty 7.5 / 12.5 / 2.5"""
    import RPi.GPIO as GPIO
    import time

    SERVO_PIN = 18
    GPIO.setwarnings(False)
    GPIO.setmode(GPIO.BCM)
    GPIO.setup(SERVO_PIN, GPIO.OUT)

    servo = GPIO.PWM(SERVO_PIN, 50)
    servo.start(0)

    try:
        while True:
            servo.ChangeDutyCycle(7.5)      # 90도
            time.sleep(1)
            servo.ChangeDutyCycle(12.5)     # 180도
            time.sleep(1)
            servo.ChangeDutyCycle(2.5)      # 0도
            time.sleep(1)
    except KeyboardInterrupt:
        servo.stop()
        GPIO.cleanup()


def ex_ultrasonic():
    """[실습 7] 초음파 거리(cm)  |  TRIG GPIO23, ECHO GPIO24 (ECHO 는 1k+2k 전압분배로 3.3V)"""
    import RPi.GPIO as GPIO
    import time

    GPIO.setwarnings(False)
    GPIO.setmode(GPIO.BCM)
    TRIG = 23
    ECHO = 24
    GPIO.setup(TRIG, GPIO.OUT)
    GPIO.setup(ECHO, GPIO.IN)

    GPIO.output(TRIG, False)
    time.sleep(2)                            # 센서 안정화

    try:
        while True:
            GPIO.output(TRIG, True)          # 10μs 펄스로 초음파 발사
            time.sleep(0.00001)
            GPIO.output(TRIG, False)

            while GPIO.input(ECHO) == False: # ECHO 가 0인 동안 → 마지막 시각 = 발사 시각
                start = time.time()
            while GPIO.input(ECHO) == True:  # ECHO 가 1인 동안 → 마지막 시각 = 수신 시각
                stop = time.time()

            check_time = stop - start
            distance = check_time * 34000 / 2
            print("Distance : %.1f cm" % (distance))
            time.sleep(0.4)
    except KeyboardInterrupt:
        GPIO.cleanup()


def ex_pir():
    """[실습 8] PIR 감지 시 노랑, 미감지 시 빨강  |  센서 GPIO4, LED R 20 / Y 21"""
    import RPi.GPIO as GPIO
    import time

    led_R = 20
    led_Y = 21
    sensor = 4
    GPIO.setwarnings(False)
    GPIO.setmode(GPIO.BCM)
    GPIO.setup(led_R, GPIO.OUT)
    GPIO.setup(led_Y, GPIO.OUT)
    GPIO.setup(sensor, GPIO.IN)

    time.sleep(5)                            # PIR 준비 시간

    try:
        while True:
            if GPIO.input(sensor) == 1:
                GPIO.output(led_Y, 1)
                GPIO.output(led_R, 0)
                print("Motion Detected !")
                time.sleep(0.2)
            if GPIO.input(sensor) == 0:
                GPIO.output(led_R, 1)
                GPIO.output(led_Y, 0)
                print("Motion Not Detected !")
                time.sleep(0.2)
    except KeyboardInterrupt:
        GPIO.cleanup()


def _open_spi():
    import spidev
    spi = spidev.SpiDev()
    spi.open(0, 0)
    spi.max_speed_hz = 100000
    return spi


def _readadc(spi, adcnum):
    if adcnum > 7 or adcnum < 0:
        return -1
    r = spi.xfer2([1, (8 + adcnum) << 4, 0])
    data = ((r[1] & 3) << 8) + r[2]
    return data


def ex_mcp3008(channel=0, label="POT"):
    """[실습 9·10] 가변저항(POT) / 조도센서(LDR) 값 0~1023  |  MCP3008 CH0"""
    import time

    spi = _open_spi()
    try:
        while True:
            value = _readadc(spi, channel)
            print("-----------------------------")
            print("%s Value: %d  (약 %.2f V)" % (label, value, value * 3.3 / 1023))
            time.sleep(0.5)
    except KeyboardInterrupt:
        pass


def ex_joystick():
    """[실습 11] 조이스틱  |  SW=CH0, VRy=CH1, VRx=CH2 (SW: 누르면 0, 안 누르면 ~1023)"""
    import time

    spi = _open_spi()
    sw_channel, vrx_channel, vry_channel = 0, 2, 1
    try:
        while True:
            sw_val  = _readadc(spi, sw_channel)
            vrx_pos = _readadc(spi, vrx_channel)
            vry_pos = _readadc(spi, vry_channel)
            print("X : {}, Y: {}, SW: {}".format(vrx_pos, vry_pos, sw_val))
            time.sleep(0.5)
    except KeyboardInterrupt:
        pass


def ex_oled_joystick():
    """[실습 12] 조이스틱 값을 OLED 에 출력  |  I2C SDA GPIO2, SCL GPIO3, 주소 0x3c"""
    import time
    import adafruit_ssd1306
    import busio
    from board import SCL, SDA
    from PIL import Image, ImageDraw, ImageFont

    spi = _open_spi()
    sw_channel, vrx_channel, vry_channel = 0, 2, 1

    i2c = busio.I2C(SCL, SDA)
    display = adafruit_ssd1306.SSD1306_I2C(128, 64, i2c)
    display.fill(0)
    display.show()

    x = 0
    y = -2                                   # padding
    font = ImageFont.load_default()
    width, height = display.width, display.height
    image = Image.new('1', (width, height))
    draw = ImageDraw.Draw(image)

    try:
        while True:
            sw_val  = _readadc(spi, sw_channel)
            vrx_pos = _readadc(spi, vrx_channel)
            vry_pos = _readadc(spi, vry_channel)

            draw.rectangle((0, 0, width, height), outline=0, fill=0)   # 매번 지우고 다시 씀
            draw.text((x, y),      ' Switch = {0:0.2f}'.format(sw_val),  font=font, fill=255)
            draw.text((x, y + 8),  ' X-axis = {0:0.2f}'.format(vrx_pos), font=font, fill=255)
            draw.text((x, y + 16), ' Y-axis = {0:0.2f}'.format(vry_pos), font=font, fill=255)

            display.image(image)
            display.show()
            time.sleep(0.5)
    except KeyboardInterrupt:
        display.fill(0)
        display.show()


EXAMPLES = [
    ("LED 깜빡이기",            ex_led_blink),
    ("버튼 polling",            ex_button_polling),
    ("버튼 callback LED 토글",  ex_button_callback),
    ("PWM LED 밝기",            ex_pwm_led),
    ("PWM 부저 음계",           ex_pwm_buzzer),
    ("PWM 서보모터",            ex_pwm_servo),
    ("초음파 HC-SR04",          ex_ultrasonic),
    ("PIR HC-SR501",            ex_pir),
    ("MCP3008 가변저항/LDR",    ex_mcp3008),
    ("조이스틱",                ex_joystick),
    ("OLED + 조이스틱",         ex_oled_joystick),
]


if __name__ == "__main__":
    for i, (name, fn) in enumerate(EXAMPLES, 1):
        print("%2d. %-22s %s" % (i, name, fn.__doc__.split("|")[-1].strip()))
    choice = input("실행할 번호 (Ctrl+C 로 종료): ")
    EXAMPLES[int(choice) - 1][1]()
