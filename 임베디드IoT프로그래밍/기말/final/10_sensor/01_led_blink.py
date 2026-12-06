#-*-coding:utf-8-*-
# 기능: LED 1초 켜고 1초 끄기 10번 반복 (BCM)
# 핀:   LED 4
# URL:  -
# 키워드: LED 깜빡 blink GPIO.output time.sleep for 기본 출력
# 실행: ~/final/py 01_led_blink.py   (종료 Ctrl+C)
# (원본: ~/docs/Lec6_GPIO_Sensors/LED_Blink.py)

# =====================================================================
# [LED_Blink.py] LED를 1초 켜고 1초 끄기를 10번 반복
#
# 핵심 개념
#  - GPIO.output(핀, 1/0) : 1 = 3.3V 출력(켜짐), 0 = 0V 출력(꺼짐)
#  - time.sleep(초) 동안 프로그램이 멈춰서 기다림 → 그동안 다른 일을 못 함 (동기식)
#  - for문이 10번 끝나면 프로그램이 스스로 종료됨 (무한루프 아님)
# =====================================================================
# 필요한 모듈을 읽어옴
import RPi.GPIO as GPIO
import time

# 사용할 GPIO 핀 번호 설정(BCM 모드)
led_pin = 4                # GPIO 4

# 불필요한 warning 제거
GPIO.setwarnings(False)
# GPIO 핀 번호 모드 설정
GPIO.setmode(GPIO.BCM)
# LED 핀을 출력으로 설정
GPIO.setup(led_pin, GPIO.OUT)

# 10번 반복문
for i in range(10):
    GPIO.output(led_pin, 1)     # LED 켜짐
    time.sleep(1)               # 1초동안 대기상태 (켜진 상태 유지)
    GPIO.output(led_pin, 0)     # LED 꺼짐 (슬라이드 주석: "LED 켜짐")
    time.sleep(1)               # 1초동안 대기상태 (꺼진 상태 유지)

GPIO.cleanup()                  # GPIO 설정 초기화
