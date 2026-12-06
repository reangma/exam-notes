// 기능: 버튼 누를 때마다 LED 토글 (아두이노판 Btn_callbak) — 강의 외 변형
// 핀:   버튼 D1 ─ GND (INPUT_PULLUP: 안 누름 HIGH, 누름 LOW),  LED D0 ─ 220Ω ─ GND
// 토픽: -
// 키워드: 아두이노 NodeMCU 버튼 digitalRead INPUT_PULLUP 토글 LED 이전 상태 비교 엣지
// 업로드: Tools > Board > NodeMCU 1.0 (ESP-12E Module), Tools > Port > COM#, → 버튼

int button_pin = D1;
int led_pin = D0;
bool light_on = false;            // 현재 LED 상태
int last_state = HIGH;            // 직전 버튼 값 (PULLUP 이라 안 누름 = HIGH)

void setup() {
  pinMode(button_pin, INPUT_PULLUP);   // 내부 pull-up → 버튼 반대쪽은 GND 에 연결
  pinMode(led_pin, OUTPUT);
  Serial.begin(115200);
}

void loop() {
  int now_state = digitalRead(button_pin);
  if (last_state == HIGH && now_state == LOW) {   // HIGH → LOW 바뀌는 순간 = 누른 순간 (파이썬의 FALLING)
    light_on = !light_on;                          // 파이썬 not 과 같음
    digitalWrite(led_pin, light_on ? HIGH : LOW);
    Serial.println(light_on ? "LED ON!" : "LED OFF!");
    delay(200);                                    // bouncetime 대신 (채터링 무시)
  }
  last_state = now_state;
  delay(10);
}

// [RPi 처럼 외부 pull-down 저항을 쓰는 경우]
//   pinMode(button_pin, INPUT);  안 누름 LOW, 누름 HIGH  → 조건을 (last_state == LOW && now_state == HIGH) 로
