#-*-coding:utf-8-*-
# 기능: 버튼 눌렸는지 0.1초마다 확인 (Polling)
# 핀:   버튼 15 (pull-down)
# URL:  -
# 키워드: 버튼 polling GPIO.input pull-down PUD_DOWN 스위치
# 실행: ~/final/py 03_btn_polling.py   (종료 Ctrl+C)
# (원본: ~/docs/Lec6_GPIO_Sensors/Btn_Polling.py)

# =====================================================================
# [Btn_Polling.py] 버튼이 눌렸는지 0.1초마다 직접 확인 (Polling 방식)
#
# 핵심 개념
#  - Polling : 프로그램이 반복문에서 "눌렸어?"를 계속 물어보는 방식
#              → 구조는 단순하지만, 확인하는 순간에만 감지됨 (0.1초 사이의 짧은 입력은 놓칠 수 있음)
#              → 버튼을 누르고 있는 동안 0.1초마다 계속 "Button pushed!"가 출력됨
#  - 반대 개념 : Event(Callback) 방식 → Btn_callbak.py 참고
#  - pull-down : 버튼을 안 눌렀을 때 핀을 0V(LOW)로 고정시켜 줌
#                (설정 안 하면 핀이 떠 있어서(floating) 0/1이 제멋대로 읽힘)
#                → 버튼 안 누름 = 0, 누름 = 1(3.3V)
# =====================================================================
# 필요한 모듈을 읽어옴
import RPi.GPIO as GPIO
import time

# 사용할 GPIO 핀 번호 설정
button_pin = 15 # GPIO 15

# 불필요한 warning 제거
GPIO.setwarnings(False)
# GPIO 핀 번호 모드 설정
GPIO.setmode(GPIO.BCM)

# button_pin(GPIO 15)을 입력으로 설정하고 pull-down 설정
GPIO.setup(button_pin, GPIO.IN, pull_up_down=GPIO.PUD_DOWN)

while 1: # 무한루프 (polling 방식: 계속해서 입력을 확인함)
    # 만약 button_pin(GPIO 15)에 3.3V(GPIO.HIGH, 1)가 입력되면 "Button pushed!"를 화면에 출력함
    if GPIO.input(button_pin) == GPIO.HIGH:
        print("Button pushed!")
    time.sleep(0.1) # 0.1초 기다림 (없으면 CPU를 100% 사용하며 엄청 빠르게 반복함)

# ※ 위가 무한루프라서 이 줄은 실행되지 않음 (Ctrl+C 시 에러로 종료됨)
#   정리까지 하려면 try / except KeyboardInterrupt 로 감싸야 함
GPIO.cleanup()
