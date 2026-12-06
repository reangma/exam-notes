#-*-coding:utf-8-*-
# 기능: 버튼 누를 때마다 LED 토글 (Event + Callback, global)
# 핀:   버튼 15  LED 4
# URL:  -
# 키워드: 버튼 콜백 callback add_event_detect RISING bouncetime global 토글 이벤트
# 실행: ~/final/py 04_btn_callback.py   (종료 Ctrl+C)
# (원본: ~/docs/Lec6_GPIO_Sensors/Btn_callbak.py)

# =====================================================================
# [Btn_callbak.py] 버튼을 누를 때마다 LED를 켜고/끄기 (Event + Callback 방식)
#
# 핵심 개념
#  - Event 방식 : "버튼 신호가 0→1로 바뀌면 이 함수를 불러줘"라고 미리 등록해 두는 방식
#                 → 신호 감지는 RPi.GPIO 내부 스레드가 백그라운드에서 해 줌 (비동기식)
#                 → 메인 코드는 다른 일을 하거나 그냥 쉬고 있어도 됨
#  - Callback  : 이벤트가 발생했을 때 "대신 호출되는" 함수 (여기선 button_callback)
#  - RISING    : 0 → 1 로 바뀌는 순간 (버튼을 "누르는 순간" 1번만 감지)
#                FALLING = 1 → 0 (떼는 순간), BOTH = 둘 다
#  - bouncetime: 버튼은 누를 때 접점이 미세하게 여러 번 떨려서(채터링) 0/1이 여러 번 바뀜
#                → 300ms 안에 다시 들어온 신호는 무시해서 1번 누름 = 1번 실행 되도록 함
#  - Polling 방식(Btn_Polling.py)과 비교: 놓치는 입력이 없고, 누르는 순간 딱 1번만 반응
# =====================================================================
# 필요한 모듈을 읽어옴
import RPi.GPIO as GPIO
import time

# 사용할 GPIO 핀 번호 설정
button_pin = 15
led_pin = 4

# 불필요한 warning 제거
GPIO.setwarnings(False)
# GPIO 핀 번호 모드 설정
GPIO.setmode(GPIO.BCM)

# button_pin(GPIO 15)을 입력으로 설정하고 pull-down 설정 (안 누름 = 0, 누름 = 1)
GPIO.setup(button_pin, GPIO.IN, pull_up_down=GPIO.PUD_DOWN)

# led_pin(GPIO 4)을 출력으로 설정
GPIO.setup(led_pin, GPIO.OUT)

# boolean 변수 설정 (현재 LED 상태를 기억하는 변수)
light_on = False

# button_callback 함수를 정의
# channel: 이벤트가 발생한 핀 번호가 자동으로 들어옴 (여기선 15)
def button_callback(channel):
    global light_on                   # 함수 내에서 변수 light_on를 수정하기 위해 global 변수로 선언
    if light_on == False:             # LED가 꺼져 있을 때
        GPIO.output(led_pin, 1)       # LED 켬
        print("LED ON!")
    else:                             # LED가 켜져 있을 때
        GPIO.output(led_pin, 0)       # LED 끔
        print("LED OFF!")
    light_on = not light_on           # False <=> True swapping

# Event handling 방식으로 GPIO 15(button_pin) 핀에 들어오는 입력이 0에서 1로 변하는 rising event를
# 감지하면 button_callback 함수를 실행함. 300ms bounce time을 설정하여 잘못된 신호를 방지함
# ※ 이 줄은 "등록"만 하고 바로 다음 줄로 넘어감 (여기서 기다리지 않음)
GPIO.add_event_detect(button_pin, GPIO.RISING, callback=button_callback, bouncetime=300)

while 1:              # 무한루프 (프로그램을 종료시키지 않고 event가 발생하면 button_callback 함수를 실행함)
    time.sleep(0.1)              # 0.1초 기다림 (메인은 그냥 살아만 있으면 됨, 버튼 감지는 백그라운드가 담당)

# ※ 위가 무한루프라서 이 줄은 실행되지 않음 (Ctrl+C 시 에러로 종료됨)
GPIO.cleanup()
