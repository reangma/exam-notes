#-*-coding:utf-8-*-
# 기능: PWM 듀티비로 서보 90 → 180 → 0도
# 핀:   서보 18 (50Hz)
# URL:  -
# 키워드: 서보 servo 모터 각도 듀티비 2.5 7.5 12.5
# 실행: ~/final/py 07_pwm_servo.py   (종료 Ctrl+C)
# (원본: ~/docs/Lec6_GPIO_Sensors/PWM_Servo.py)

# =====================================================================
# [PWM_Servo.py] PWM 듀티비로 서보모터 각도 제어 (90도 → 180도 → 0도 반복)
#
# 핵심 개념
#  - 서보모터는 50Hz(주기 20ms) 신호에서 "켜져 있는 시간(펄스 폭)"을 보고 각도를 정함
#
#      듀티비    켜진 시간 (20ms x 듀티비)    각도
#       2.5%        0.5ms                    0도
#       7.5%        1.5ms                   90도
#      12.5%        2.5ms                  180도
#
#    → 각도와 듀티비 공식: duty = 2.5 + (각도 / 180) * 10
#  - LED에서는 듀티비 = 밝기, 서보에서는 듀티비 = 각도 (같은 PWM, 다른 의미)
#  - ChangeDutyCycle()은 바로 리턴되고 모터는 그 뒤에 움직이기 시작함
#    → time.sleep(1)은 모터가 실제로 그 각도까지 돌아갈 시간을 주는 것
#  - 모터마다 0.5~2.5ms 범위가 조금씩 달라서 끝 각도에서 "지지직" 떨면 2.5/12.5를 약간 안쪽으로 조절
# =====================================================================
# 필요한 라이브러리를 불러옴
import RPi.GPIO as GPIO
import time

# 서보모터를 PWM으로 제어할 GPIO 핀 번호 설정
SERVO_PIN = 18

# 불필요한 warning 제거, GPIO핀의 번호 모드 설정
GPIO.setwarnings(False)
GPIO.setmode(GPIO.BCM)

# GPIO 18번 핀을 출력으로 설정
GPIO.setup(SERVO_PIN, GPIO.OUT)

# PWM 인스턴스 servo를 만들고 GPIO 18번을 PWM 핀으로 설정하고 주파수는 50Hz으로 설정 (서보 표준 주파수)
servo = GPIO.PWM(SERVO_PIN,50)
# duty cycle을 0으로 설정하여 PWM 시작 (0 = 신호 없음 → 모터가 힘을 주지 않음)
servo.start(0)

try:
    while True:
        # duty cycle를 변경하여 서보모터를 원하는 만큼 움직임
        servo.ChangeDutyCycle(7.5)  # 90도  (1.5ms 펄스)
        time.sleep(1)               # 모터가 돌아갈 시간
        servo.ChangeDutyCycle(12.5) # 180도 (2.5ms 펄스)
        time.sleep(1)
        servo.ChangeDutyCycle(2.5)  # 0도   (0.5ms 펄스)
        time.sleep(1)

except KeyboardInterrupt:
        servo.stop()
        GPIO.cleanup()
