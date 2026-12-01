#include <assert.h>
#include <math.h>
#include <stdio.h>
#include <string.h>
#include "../UltrasonicReading.h"
int main() {
    UltrasonicReading r;
    assert(!r.fresh(0) && !strcmp(r.state(0),"WAITING"));
    r.accept(2915,1000);
    assert(r.valid && fabsf(r.cm-50.0f)<0.02f && r.sequence==1);
    assert(r.fresh(2500) && !r.fresh(2501));
    assert(!strcmp(r.state(2501),"STALE"));
    r.accept(0,2600);
    assert(!r.valid && !strcmp(r.state(2600),"NO_ECHO"));
    r.accept(100,2700);
    assert(!r.valid && !strcmp(r.state(2700),"OUT_OF_RANGE"));
    r.accept(25000,2800);
    assert(!r.valid && !strcmp(r.state(2800),"OUT_OF_RANGE"));
    r.accept(116,2900); assert(!r.valid);
    r.accept(117,3000); assert(r.valid);
    r.accept(23323,3100); assert(r.valid);
    r.accept(23324,3200); assert(!r.valid);
    r.accept(2915,UINT32_MAX-100);
    assert(r.fresh(50) && !r.fresh(1500));
    r.accept(5831,1600);
    assert(r.valid && fabsf(r.cm-100.0f)<0.02f && !strcmp(r.state(1600),"OK"));
    puts("PASS: distance conversion, timeout, boundaries, expiry, recovery, millis wrap");
}
