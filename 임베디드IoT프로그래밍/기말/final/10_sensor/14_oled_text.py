#-*-coding:utf-8-*-
# 기능: OLED 에 글자 몇 줄 출력하는 최소 코드 (show 함수로 재사용)
# 핀:   OLED I2C (SDA=GPIO2, SCL=GPIO3, 주소 0x3C)
# URL:  -
# 키워드: OLED SSD1306 글자 출력 최소 텍스트 화면 지우기 show 함수
# 실행: ~/final/py 14_oled_text.py   (종료 Ctrl+C)

import time
import adafruit_ssd1306
import busio
from board import SCL, SDA
from PIL import Image, ImageDraw, ImageFont

i2c = busio.I2C(SCL, SDA)                               # I2C 연결
display = adafruit_ssd1306.SSD1306_I2C(128, 64, i2c)   # 128x64 OLED (주소 기본 0x3C)
display.fill(0)                                         # 화면 지우기
display.show()

width = display.width
height = display.height
image = Image.new('1', (width, height))                 # 흑백 그림판
draw = ImageDraw.Draw(image)
font = ImageFont.load_default()


def oled_show(*lines):
    """oled_show("첫 줄", "둘째 줄", ...) → 한 줄 8픽셀씩 아래로 (64픽셀이라 최대 8줄)"""
    draw.rectangle((0, 0, width, height), outline=0, fill=0)    # 그림판 지우기 (검정)
    y = -2                                                      # padding
    for line in lines:
        draw.text((0, y), str(line), font=font, fill=255)       # 흰 글자
        y += 8
    display.image(image)                                        # 그림판 → OLED
    display.show()                                              # 실제 표시


if __name__ == "__main__":
    count = 0
    try:
        while True:
            oled_show("Hello OLED", "count = %d" % count, time.strftime("%H:%M:%S"))
            count += 1
            time.sleep(1)
    except KeyboardInterrupt:
        display.fill(0)
        display.show()
