#-*-coding:utf-8-*-
# 기능: [중간 1] 조이스틱 값 → OLED 출력 (흰 바탕 검정 글자), SW < 500 이면 Switch = ON
# 핀:   MCP3008 SW CH0  Y CH1  X CH2 + OLED I2C
# URL:  -
# 키워드: 중간 조이스틱 OLED 흰 바탕 반전 fill 255 스위치 ON OFF 500
# 실행: ~/final/py mid1_joystick_oled.py   (종료 Ctrl+C)
# (원본: ~/mid_term/*_mid_exam_prog1.py)

import time
import spidev
import adafruit_ssd1306
from PIL import Image, ImageDraw, ImageFont
from board import SCL, SDA
import busio

def readadc(adcnum):
    if adcnum > 7 or adcnum < 0:
        return -1

    r = spi.xfer2([1, (8+adcnum) << 4, 0])
    data = ((r[1] & 3) << 8) + r[2]
    return data

# MCP3008 채널 설정
sw_channel = 0
vrx_channel = 2
vry_channel = 1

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
    # 스위치, X, Y 축 포지션에 따른 디지털 전압값을 읽어 옴
    sw_val = readadc(sw_channel)
    vrx_pos = readadc(vrx_channel)
    vry_pos = readadc(vry_channel)
    if sw_val < 500:
        stat = "ON"
    else:
        stat = "OFF"
    # 측정값을 모니터 화면에 출력
    print('Switch = {0:0.2f}'.format(sw_val))
    print('X-axis = {0:0.2f}'.format(vrx_pos))
    print('Y-axis = {0:0.2f}'.format(vry_pos))

    draw.rectangle((0,0,width,height), outline=0, fill=255)
    draw.text((x,y),f"Switch = {stat}", font=font, fill=0)
    draw.text((x,y+8),   ' Switch = {0:0.2f}'.format(sw_val), font=font, fill=0)
    draw.text((x,y+16), ' X-axis = {0:0.2f}'.format(vrx_pos),font=font, fill=0)
    draw.text((x,y+24),' Y-axis = {0:0.2f}'.format(vry_pos), font=font, fill=0)

    # 갱신된 픽셀들로 구성된 OLED 화면 보여줌 (그림판 → OLED로 전송 → 표시)
    display.image(image)
    display.show()

    # 딜레이 시간 0.5초
    time.sleep(0.5)
