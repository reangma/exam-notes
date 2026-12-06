#-*-coding:utf-8-*-
# 기능: [중간 2] 버튼으로 측정 on/off 토글 → LDR ≥ 500 이면 빨강 1Hz 깜빡 / 아니면 녹색 1Hz 깜빡
# 핀:   버튼 15  빨강 LED 20  녹색 LED 21  LDR=MCP3008 CH0
# URL:  -
# 키워드: 중간 버튼 토글 global LDR 조도 500 PWM 깜빡 빨강 녹색
# 실행: ~/final/py mid2_button_ldr_led.py   (종료 Ctrl+C)
# 메모: on_off False 일 때 continue 만 돌아서 CPU 100% → if 안에 time.sleep(0.1) 넣는 게 좋음
# (원본: ~/mid_term/*_mid_exam_prog2.py)

import spidev
import time
import RPi.GPIO as GPIO

# 딜레이 시간(센서 측정 간격)
delay = 0.5
# MCP3008 채널중 센서에 연결한 채널 설정
ldr_channel = 0
LED = 20
LED2 = 21
button_pin = 15

# boolean 변수 설정 (현재 LED 상태를 기억하는 변수)
on_off = False


GPIO.setmode(GPIO.BCM)

GPIO.setup(button_pin, GPIO.IN, pull_up_down=GPIO.PUD_DOWN)
GPIO.setup(LED, GPIO.OUT, initial=GPIO.LOW) 
GPIO.setup(LED2, GPIO.OUT, initial=GPIO.LOW) 

# SPI 인스턴스 spi 생성
spi = spidev.SpiDev()
# SPI 통신 시작
spi.open(0,0)
# SPI 통신 속도 설정
spi.max_speed_hz = 100000

p1 = GPIO.PWM(LED, 1)
p2 = GPIO.PWM(LED2, 1)

# duty cycle을 0으로 설정하여 PWM 시작
p1.start(0)
p2.start(0)


def button_callback(channel):
    global on_off    
    print(on_off)
    
    on_off = not on_off        # False <=> True swapping
# MCP3008의 0~7까지 8개의 채널에 입력된 아날로그 전압값을 MCP3008이 디지털값으로 변환하여 SPI 통신을 통해
# MCP3008에서 라즈베리 파이로 읽어옴
def readadc(adcnum):
    if adcnum > 7 or adcnum < 0:
        return -1
    r = spi.xfer2([1, (8+adcnum) << 4, 0]) # MCP3008의 adcnum번 채널에 입력된 아날로그 전압값을 MCP3008이 디지털로
                                           # 변환한 값을 SPI 통신을 통해 라즈베리 파이로 읽어옴
    data = ((r[1] & 3) << 8) + r[2]    # data: MCP3008를 통해 아날로그 전압값을 디지털로 변환한 값
    return data # r[0]은 무시됨, r[1]의 하위 2비트는 ADC 값의 상위 2비트가 되고 r[2]의 8비트는 ACD 데이터의 하위 8비트가 됨
                # 이 비트들을 합쳐서 총 10비트의 데이터가 최종적으로 MCP3008를 통해 아날로그 전압값을 디지털로 변환한 값이 됨
GPIO.add_event_detect(button_pin, GPIO.RISING, callback=button_callback, bouncetime=300)

while True:
    # readadc 함수로 ldr_channel의 SPI 데이터를 읽어옴
    if on_off == False:
        continue
    ldr_value = readadc(ldr_channel) # ldr_value: MCP3008를 통해 아날로그 전압값을 디지털로 변환한 값 (0~1023)
    print("-----------------------------")
    print("LDR Value: %d"%(ldr_value))

    if ldr_value >= 500:
        p1.ChangeDutyCycle(50)             # 빨간색 LED: 1초 주기 중 0.5초 켜짐 (깜빡임)
        p2.ChangeDutyCycle(0)              # 녹색 LED 끔
    else:
        p1.ChangeDutyCycle(0)              # 빨간색 LED 끔
        p2.ChangeDutyCycle(50)   

    time.sleep(delay) # delay 시간만큼 기다림
