output "alarm_id" {
  value = oci_monitoring_alarm.memory_pressure.id
}

output "topic_id" {
  value = oci_ons_notification_topic.alerts.id
}

output "test_surface" {
  value = {
    severity      = oci_monitoring_alarm.memory_pressure.severity
    namespace     = oci_monitoring_alarm.memory_pressure.namespace
    enabled       = oci_monitoring_alarm.memory_pressure.is_enabled
    dest_is_topic = one([for d in oci_monitoring_alarm.memory_pressure.destinations : d]) == oci_ons_notification_topic.alerts.id
  }
}
