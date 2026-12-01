#pragma once
#include <Arduino.h>
#include "UltrasonicReading.h"

inline void beginUltrasonic() {
    pinMode(UltrasonicConfig::TRIG_PIN, OUTPUT);
    digitalWrite(UltrasonicConfig::TRIG_PIN, LOW);
    pinMode(UltrasonicConfig::ECHO_PIN, INPUT);
}

inline void sampleUltrasonic(UltrasonicReading &reading) {
    digitalWrite(UltrasonicConfig::TRIG_PIN, LOW);
    delayMicroseconds(2);
    digitalWrite(UltrasonicConfig::TRIG_PIN, HIGH);
    delayMicroseconds(10);
    digitalWrite(UltrasonicConfig::TRIG_PIN, LOW);
    // Core 4.0.9 分別對等待開始與等待結束設限，最差約 60ms，非完全非阻塞。
    const uint32_t pulse = pulseIn(UltrasonicConfig::ECHO_PIN, HIGH, UltrasonicConfig::TIMEOUT_US);
    reading.accept(pulse, millis());
}

inline void printUltrasonicCsv(const UltrasonicReading &r, uint32_t now) {
    // 可從 Serial log 篩出 DIST, 開頭的行。失效時距離留空，不能當成 0cm。
    Serial.print("DIST,"); Serial.print(r.sampledMs);
    Serial.print(','); Serial.print(r.sequence);
    Serial.print(','); Serial.print(r.echoUs);
    Serial.print(',');
    if (r.valid && r.fresh(now)) Serial.print(r.cm, 1);
    Serial.print(','); Serial.println(r.state(now));
}
