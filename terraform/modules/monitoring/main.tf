resource "oci_ons_notification_topic" "alerts" {
  compartment_id = var.compartment_ocid
  name           = "ci-jobs-alerts"
}

resource "oci_ons_subscription" "email" {
  compartment_id = var.compartment_ocid
  topic_id       = oci_ons_notification_topic.alerts.id
  protocol       = "EMAIL"
  endpoint       = var.alarm_email
}

resource "oci_monitoring_alarm" "memory_pressure" {
  compartment_id        = var.compartment_ocid
  display_name          = "ci-jobs-memory-pressure"
  metric_compartment_id = var.compartment_ocid
  namespace             = "oci_computecontainerinstance"
  query                 = "MemoryUtilization[1m]{resourceId = \"${var.container_instance_id}\"}.mean() > 90"
  severity              = "CRITICAL"
  is_enabled            = true
  destinations          = [oci_ons_notification_topic.alerts.id]
  pending_duration      = "PT5M"
  body                  = "Batch job container is near its memory limit; check job sizing."
}
