#-*-coding:utf-8-*-
# 기능: PIR 인체 감지 → 감지 노란 LED / 미감지 빨간 LED
# 핀:   PIR 4  LED_R 20  LED_Y 21
# URL:  -
# 키워드: PIR HC-SR501 인체 움직임 감지 모션
# 실행: ~/final/py 09_pir.py   (종료 Ctrl+C)
# (원본: ~/docs/Lec6_GPIO_Sensors/HC_SR501.py)

# =====================================================================
# [HC_SR501.py] PIR(인체 감지) 센서로 움직임 감지 → 감지되면 노란색, 아니면 빨간색 LED
#
# 핵심 개념
#  - PIR 센서는 사람/동물이 내는 적외선(열)의 "변화"를 감지함 → 가만히 있으면 감지 안 될 수 있음
#  - 출력은 디지털: 감지 = 3.3V(1), 미감지 = 0V(0) → GPIO.input()으로 바로 읽음 (ADC 불필요)
#  - 센서 뒷면 가변저항 2개로 감도(거리)와 감지 후 HIGH 유지 시간을 조절할 수 있음
#    → 한 번 감지되면 몇 초 동안 계속 1이 나오는 건 정상
#  - 전원을 켠 직후에는 센서가 안정화되는 시간이 필요 (그래서 time.sleep(5))
# =====================================================================

# 필요한 라이브러리를 불러옴
import RPi.GPIO as GPIO
import time

# 노란색 LED, 빨간색 LED, PIR 센서의 GPIO 핀 번호 설정
led_R = 20
led_Y = 21
sensor = 4

# 불필요한 warning 제거, GPIO핀의 번호 모드 설정
GPIO.setwarnings(False)
GPIO.setmode(GPIO.BCM)

# LED의 GPIO 핀(led_R, led_Y)을 출력으로 설정하고 PIR 센서의 GPIO 핀(sensor)을 입력으로 설정
GPIO.setup(led_R, GPIO.OUT)
GPIO.setup(led_Y, GPIO.OUT)
GPIO.setup(sensor, GPIO.IN)

print("PIR Ready ....")
time.sleep(5)                          # PIR 센서 준비 시간

try:
    while True:
        # PIR 센서는 사람의 움직임을 감지한 경우 3.3V(high 신호,1)을 출력하므로 PIR 센서의 GPIO 핀(sensor)은 3.3V(high 신호,1)을 입력받음
        if GPIO.input(sensor) == 1:
            GPIO.output(led_Y, 1)            # 노란색 LED 켬
            GPIO.output(led_R, 0)            # 빨간색 LED 끔
            print("Motion Detected !")
            time.sleep(0.2)
        # PIR 센서는 사람의 움직임을 감지하지 못한 경우 0V(low 신호,0)을 출력하므로 PIR 센서의 GPIO 핀(sensor)은 0V(low 신호,0)을 입력받음
        # (if/else가 아니라 if를 두 번 쓴 것이라 센서 값을 매번 새로 읽음)
        if GPIO.input(sensor) == 0:
            GPIO.output(led_R, 1)            # 빨간색 LED 켬
            GPIO.output(led_Y, 0)            # 노란색 LED 끔
            print("Motion Not Detected !")
            time.sleep(0.2)
except KeyboardInterrupt:
    print("Stopped by User")
    GPIO.cleanup()
