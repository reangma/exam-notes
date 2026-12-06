#-*-coding:utf-8-*-
# 기능: [Lec7 퀴즈] 초음파 거리 < 30cm → 빨간 LED 1Hz 깜빡, 아니면 녹색 LED 1Hz 깜빡
# 핀:   TRIG 23  ECHO 24  빨강 LED 20  녹색 LED 21
# URL:  -
# 키워드: 퀴즈 초음파 거리 30cm PWM 1Hz 깜빡 빨강 녹색 LED 조건
# 실행: ~/final/py lec07_quiz_distance_led.py   (종료 Ctrl+C)
# (원본: ~/07_quiz/*_lec7_quiz.py)

# 필요한 라이브러리를 불러옴
import RPi.GPIO as GPIO
import time

# 불필요한 warning 제거, GPIO핀의 번호 모드 설정
GPIO.setwarnings(False)
GPIO.setmode(GPIO.BCM)

# trigger 핀과 echo 핀의 GPIO 핀 번호 설정
TRIG = 23
ECHO = 24
led_pin_1 = 20      # 빨간색 LED
led_pin_2 = 21      # 녹색 LED
print("Distance measurement in process")

# trigger 핀과 echo 핀을 각각 출력과 입력으로 설정
GPIO.setup(TRIG, GPIO.OUT)
GPIO.setup(ECHO, GPIO.IN)

GPIO.setup(led_pin_1, GPIO.OUT)
GPIO.setup(led_pin_2, GPIO.OUT)


# trigger 핀으로부터 0V(0, False) 출력 (즉, 출력하지 않음)
GPIO.output(TRIG, False)
print("Waiting for sensor to settle")
time.sleep(2)
# PWM 인스턴스 p1(빨간색 LED), p2(녹색 LED)를 만들고 주파수는 1Hz(주기 1초)로 설정
p1 = GPIO.PWM(led_pin_1, 1)
p2 = GPIO.PWM(led_pin_2, 1)

# duty cycle을 0으로 설정하여 PWM 시작
p1.start(0)
p2.start(0)


try:
    while True:
        GPIO.output(TRIG, True)            # trigger 핀으로부터 3.3V(1, True) 출력 (초음파 발사)
        time.sleep(0.00001)                # 10us 기다림
        GPIO.output(TRIG, False)           # trigger 핀으로부터 0V(0, False) 출력 (즉, 출력하지 않음)

        start = time.time()                # echo 루프가 한 번도 실행되지 않을 경우를 대비해 초기화
        stop = time.time()
        while GPIO.input(ECHO) == False:   # echo 핀에 0V(0, False) 입력될 경우
            start = time.time()            # time.time(): 1970년 1월 1일 0시 0분 0초이후 경과한 시간을 초단위로 반환
        while GPIO.input(ECHO) == True:    # echo 핀에 3.3V(1, True) 입력될 경우 (물체에 반사되어 초음파 수신)
            stop = time.time()

        check_time = stop - start              # 초음파가 발사되어 수신될 때까지 걸린 시간
        distance = check_time * 34300 / 2      # 초음파센서와 물체와의 거리 계산
        print("Distance : %.1f cm"%(distance))

        if distance < 30:
            p1.ChangeDutyCycle(50)             # 빨간색 LED: 1초 주기 중 0.5초 켜짐 (깜빡임)
            p2.ChangeDutyCycle(0)              # 녹색 LED 끔
        else:
            p1.ChangeDutyCycle(0)              # 빨간색 LED 끔
            p2.ChangeDutyCycle(50)             # 녹색 LED: 1초 주기 중 0.5초 켜짐 (깜빡임)

        time.sleep(0.4)                        # 0.4초 간격으로 센서 측정
except KeyboardInterrupt:
    print("Measurement stopped by User")
finally:
    p1.stop()
    p2.stop()
    GPIO.cleanup()
