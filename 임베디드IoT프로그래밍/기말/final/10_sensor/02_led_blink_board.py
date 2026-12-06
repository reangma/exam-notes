#-*-coding:utf-8-*-
# 기능: LED 0.5초 간격 무한 깜빡 (BOARD 모드 8번 핀)
# 핀:   LED BOARD 8번 (= BCM 14)
# URL:  -
# 키워드: LED 깜빡 BOARD 모드 물리 핀 번호 initial LOW KeyboardInterrupt
# 실행: ~/final/py 02_led_blink_board.py   (종료 Ctrl+C)
# (원본: ~/docs/Lec3_Linux_Basics/led_ex01.py)

# =====================================================================
# [led_ex01.py] LED를 0.5초 간격으로 계속 깜빡이기 (GPIO 기본 출력)
#
# 핵심 개념
#  - GPIO.output(핀, HIGH/LOW) : 핀에 3.3V(켜짐) 또는 0V(꺼짐)를 직접 출력
#  - 켜고 끄는 "시간"은 time.sleep()이 정함 → 프로그램이 직접 기다려야 함 (동기식)
#    (PWM을 쓰면 기다리지 않고 백그라운드에서 깜빡이게 할 수 있음 → PWM_LED.py 참고)
#  - BOARD 모드: 핀 번호 = 보드에 적힌 물리적 순서 번호 (8번 핀 = BCM 기준 GPIO 14)
#    BCM 모드  : 핀 번호 = GPIO 번호 (Lec6 예제들은 모두 BCM 사용)
# =====================================================================
import RPi.GPIO as GPIO
import time

GPIO.setmode(GPIO.BOARD)        # 물리적 핀 순서 번호 사용

LED = 8                         # 보드의 8번 핀

GPIO.setup(LED, GPIO.OUT, initial=GPIO.LOW)   # 출력으로 설정, 시작할 때는 꺼진 상태(LOW)

try:
    while 1:
        GPIO.output(LED, GPIO.HIGH)   # 켜기 (3.3V)
        time.sleep(0.5)               # 0.5초 동안 켜진 상태 유지

        GPIO.output(LED, GPIO.LOW)    # 끄기 (0V)
        time.sleep(0.5)               # 0.5초 동안 꺼진 상태 유지 → 주기 1초로 깜빡임
except KeyboardInterrupt:             # Ctrl+C를 누르면 여기로 와서 무한루프를 빠져나옴
    pass                              # (Ctrl+Z는 종료가 아니라 일시정지이므로 주의)

GPIO.cleanup()                        # 사용한 핀 설정 초기화 (다음 프로그램과 충돌 방지)
