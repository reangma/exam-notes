#-*-coding:utf-8-*-
# 기능: [중간 3] 버튼 누를 때마다 초음파 거리 측정 → OLED 에 Distance < 10cm / >= 10cm 표시
# 핀:   버튼 15  TRIG 23  ECHO 24 + OLED I2C
# URL:  -
# 키워드: 중간 버튼 콜백 초음파 거리 10cm OLED global
# 실행: ~/final/py mid3_button_distance_oled.py   (종료 Ctrl+C)
# 메모: 콜백 안 while 전에 start = stop = time.time() 넣으면 NameError 안전
# (원본: ~/mid_term/*_mid_exam_prog3.py)

import time
import spidev
import adafruit_ssd1306
from PIL import Image, ImageDraw, ImageFont
import RPi.GPIO as GPIO
from board import SCL, SDA
import busio


coment = "Button Not Pushed"
distance = 0

GPIO.setwarnings(False)
GPIO.setmode(GPIO.BCM)



TRIG = 23     # 출력: 초음파 발사 명령
ECHO = 24     # 입력: 초음파가 돌아왔는지 신호
button_pin = 15


GPIO.setup(TRIG, GPIO.OUT)
GPIO.setup(ECHO, GPIO.IN)
# 버튼
GPIO.setup(button_pin, GPIO.IN, pull_up_down=GPIO.PUD_DOWN)

def button_callback(channel):
    global coment
    global distance
    GPIO.output(TRIG, True)            # trigger 핀으로부터 3.3V(1, True) 출력 (초음파 발사)
    time.sleep(0.00001)                # 10us 기다림
    GPIO.output(TRIG, False)           # trigger 핀으로부터 0V(0, False) 출력 (즉, 출력하지 않음)

    # ⚠ 아래 while문이 한 번도 안 돌면 start/stop 변수가 안 만들어져 NameError가 날 수 있음
    #   (안전하게 하려면 while문 전에 start = stop = time.time() 으로 초기화)
    while GPIO.input(ECHO) == False:   # echo 핀에 0V(0, False) 입력될 경우
        start = time.time()            # time.time(): 1970년 1월 1일 0시 0분 0초이후 경과한 시간을 초단위로 반환
                                        # → ECHO가 HIGH로 바뀌기 직전까지 계속 갱신 = 발사 시각
    while GPIO.input(ECHO) == True:    # echo 핀에 3.3V(1, True) 입력될 경우 (물체에 반사되어 초음파 수신)
        stop = time.time()             # → ECHO가 LOW로 떨어지기 직전까지 계속 갱신 = 수신 시각

    check_time = stop - start              # 초음파가 발사되어 수신될 때까지 걸린 시간 (왕복)
    distance = check_time * 34000 / 2      # 초음파센서와 물체와의 거리 계산 (cm, 왕복이므로 /2)
    if distance < 10:
        coment = "Distance < 10cm"
    else:
        coment = "Distance >= 10cm"
        
    print("Distance : %.1f cm"%(distance))

GPIO.add_event_detect(button_pin, GPIO.RISING, callback=button_callback, bouncetime=300)
spi = spidev.SpiDev()
spi.open(0,0)
spi.max_speed_hz = 100000


# I2C interface 생성
i2c = busio.I2C(SCL, SDA)

# 해상도가 128 X 64 픽셀인 SSD1306 OLED class의 인스턴스 display 생성(addr = 연결된 OLED 주소)
display = adafruit_ssd1306.SSD1306_I2C(128, 64, i2c)
#display = adafruit_ssd1306.SSD1306_I2C(128, 32, i2c, addr=0x3C)

# OLED 화면 초기화
display.fill(0)
# 갱신된 픽셀들로 구성된 OLED 화면 보여줌
display.show()

# OLED 화면에 출력할 직사각형과 문자열의 left top corner 위치(x,y) 설정
x = 0
padding = -2
y = padding

# OLED 화면에 출력할 문자열의 폰트 설정
font = ImageFont.load_default()

# 주워진 mode('1';흑백화면)과 크기(width,height)를 가지고 이미지 생성
width = display.width
height = display.height
image = Image.new('1', (width, height))

# 이미지 상에 그리기를 수행할 object 생성
draw = ImageDraw.Draw(image)

# 이미지상에 직사각형 그리기[위치와 크기, 윤곽선색(outline), 채우기색(fill) 설정]
# → 화면 전체를 검정으로 칠함 = 그림판 지우기
draw.rectangle((0,0,width,height), outline=0, fill=255) # 0: 검정색, 255: 흰색


while True:
    draw.rectangle((0,0,width,height), outline=0, fill=255)

    draw.text((x,y),   f"{coment}", font=font, fill=0)
    draw.text((x,y+8), "Distance : %.1f cm"%(distance),font=font, fill=0)

    # 갱신된 픽셀들로 구성된 OLED 화면 보여줌 (그림판 → OLED로 전송 → 표시)
    display.image(image)
    display.show()

    # 딜레이 시간 0.5초
    time.sleep(0.5)
