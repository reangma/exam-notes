#-*-coding:utf-8-*-
# 기능: 초음파로 거리 측정 0.4초 간격 출력
# 핀:   TRIG 23  ECHO 24
# URL:  -
# 키워드: 초음파 HC-SR04 거리 cm TRIG ECHO 34000
# 실행: ~/final/py 08_ultrasonic.py   (종료 Ctrl+C)
# (원본: ~/docs/Lec6_GPIO_Sensors/HC_SR04.py)

# =====================================================================
# [HC_SR04.py] 초음파 센서로 물체까지의 거리 측정 (0.4초 간격)
#
# 핵심 개념 ─ 측정 순서
#  1) TRIG 핀에 10us 동안 HIGH → 센서가 초음파(40kHz)를 발사함
#  2) 발사하는 순간 ECHO 핀이 HIGH가 되고, 반사파가 돌아오면 LOW로 떨어짐
#        ECHO: ___|‾‾‾‾‾‾‾‾‾‾‾‾‾|___
#                start          stop      → HIGH였던 시간 = 초음파 왕복 시간
#  3) 거리 = 왕복 시간 x 음속 / 2
#     - 음속 ≈ 340m/s = 34000cm/s (실온 기준 약 34300cm/s)
#     - "/ 2" 는 갔다가 돌아온 거리이므로 편도로 나누는 것
#     - 예) 왕복 0.001초 → 0.001 x 34000 / 2 = 17cm
#
#  - 이 방식은 while문으로 ECHO를 계속 확인하는 Polling 방식임
# =====================================================================
# 필요한 라이브러리를 불러옴
import RPi.GPIO as GPIO
import time

# 불필요한 warning 제거, GPIO핀의 번호 모드 설정
GPIO.setwarnings(False)
GPIO.setmode(GPIO.BCM)

# trigger 핀과 echo 핀의 GPIO 핀 번호 설정
TRIG = 23     # 출력: 초음파 발사 명령
ECHO = 24     # 입력: 초음파가 돌아왔는지 신호
print("Distance measurement in process")

# trigger 핀과 echo 핀을 각각 출력과 입력으로 설정
GPIO.setup(TRIG, GPIO.OUT)
GPIO.setup(ECHO, GPIO.IN)

# trigger 핀으로부터 0V(0, False) 출력 (즉, 출력하지 않음)
GPIO.output(TRIG, False)
print("Waiting for sensor to settle")
time.sleep(2)                 # 센서가 안정될 때까지 2초 대기

try:
    while True:
        GPIO.output(TRIG, True)            # trigger 핀으로부터 3.3V(1, True) 출력 (초음파 발사)
        time.sleep(0.00001)                # 10us 기다림
        GPIO.output(TRIG, False)           # trigger 핀으로부터 0V(0, False) 출력 (즉, 출력하지 않음)

        start = stop = time.time()         # 아래 while문이 한 번도 안 돌 때 NameError 방지
        while GPIO.input(ECHO) == False:   # echo 핀에 0V(0, False) 입력될 경우
            start = time.time()            # time.time(): 1970년 1월 1일 0시 0분 0초이후 경과한 시간을 초단위로 반환
                                           # → ECHO가 HIGH로 바뀌기 직전까지 계속 갱신 = 발사 시각
        while GPIO.input(ECHO) == True:    # echo 핀에 3.3V(1, True) 입력될 경우 (물체에 반사되어 초음파 수신)
            stop = time.time()             # → ECHO가 LOW로 떨어지기 직전까지 계속 갱신 = 수신 시각

        check_time = stop - start              # 초음파가 발사되어 수신될 때까지 걸린 시간 (왕복)
        distance = check_time * 34000 / 2      # 초음파센서와 물체와의 거리 계산 (cm, 왕복이므로 /2)
        print("Distance : %.1f cm"%(distance))
        time.sleep(0.4)                        # 0.4초 간격으로 센서 측정
except KeyboardInterrupt:
    print("Measurement stopped by User")
    GPIO.cleanup()
