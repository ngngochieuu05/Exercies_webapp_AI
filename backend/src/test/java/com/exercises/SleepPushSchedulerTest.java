package com.exercises;
import org.junit.jupiter.api.Test;
import java.time.*;
import java.util.Set;
import static org.junit.jupiter.api.Assertions.*;
class SleepPushSchedulerTest {
 @Test void wakeFollowsPreviousNightsWeekday() {
  var now = LocalDateTime.of(2026,12,1,6,1);
  assertEquals(1, SleepPushScheduler.due(now,22,0,480,Set.of(1),null).size());
  assertTrue(SleepPushScheduler.due(now,22,0,480,Set.of(2),null).isEmpty());
 }
 @Test void oneTimeOnlyAndNoOldBacklog() {
  var now=LocalDateTime.of(2026,11,30,22,1);
  assertEquals(1,SleepPushScheduler.due(now,22,0,480,Set.of(),now.toLocalDate()).size());
  assertTrue(SleepPushScheduler.due(now,22,0,480,Set.of(),now.toLocalDate().minusDays(1)).isEmpty());
  assertTrue(SleepPushScheduler.due(now.plusMinutes(5),22,0,480,Set.of(1),null).isEmpty());
 }
}
