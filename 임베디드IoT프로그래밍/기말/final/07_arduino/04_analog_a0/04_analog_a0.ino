// 기능: A0 아날로그 값(0~1023) 읽어서 시리얼 출력 + 500 이상이면 LED ON (아두이노판 LDR/가변저항) — 강의 외 변형
// 핀:   센서 출력 → A0 (NodeMCU 는 ADC 내장, MCP3008 필요 없음),  LED D0
// 토픽: -
// 키워드: 아두이노 NodeMCU analogRead A0 아날로그 LDR 조도 가변저항 시리얼 모니터 Serial.println 500 조건
// 업로드: Tools > Board > NodeMCU 1.0 (ESP-12E Module), Tools > Port > COM#, → 버튼

int led_pin = D0;

void setup() {
  pinMode(led_pin, OUTPUT);
  Serial.begin(115200);           // 시리얼 모니터 속도도 115200 으로 맞추기
}

void loop() {
  int value = analogRead(A0);     // 0 ~ 1023  (파이썬 readadc(0) 과 같은 역할)
  Serial.print("A0 Value: ");
  Serial.println(value);

  if (value >= 500) {
    digitalWrite(led_pin, HIGH);
  } else {
    digitalWrite(led_pin, LOW);
  }
  delay(500);                     // 0.5초 (ms 단위!)
}
