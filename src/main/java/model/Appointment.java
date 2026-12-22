package model;

import java.sql.Date;
import java.sql.Timestamp;

public class Appointment {
    private int id;
    private String bookingCode;
    private int patientId;
    private int patientProfileId;
    private int doctorId;
    private Integer serviceId;
    private Date appointmentDate;
    private int slotId;
    private String symptoms;
    private Integer queueNumber;
    private String status; // PENDING, CONFIRMED, CHECKED_IN, COMPLETED, CANCELLED
    private String cancelReason;
    private Timestamp createdAt;

    // Join display fields
    private String patientName;
    private String patientPhone;
    private String relationship;
    private String patientGender;
    private Date patientDob;
    private String patientMedicalHistory;
    private String doctorName;
    private String specialtyName;
    private String roomNumber;
    private String serviceName;
    private long consultationFee;
    private long serviceFee;
    private String slotLabel;
    private boolean hasReview;
    private boolean hasRecord;

    public Appointment() {}

    public int getId() { return id; }
    public void setId(int id) { this.id = id; }

    public String getBookingCode() { return bookingCode; }
    public void setBookingCode(String bookingCode) { this.bookingCode = bookingCode; }

    public int getPatientId() { return patientId; }
    public void setPatientId(int patientId) { this.patientId = patientId; }

    public int getPatientProfileId() { return patientProfileId; }
    public void setPatientProfileId(int patientProfileId) { this.patientProfileId = patientProfileId; }

    public int getDoctorId() { return doctorId; }
    public void setDoctorId(int doctorId) { this.doctorId = doctorId; }

    public Integer getServiceId() { return serviceId; }
    public void setServiceId(Integer serviceId) { this.serviceId = serviceId; }

    public Date getAppointmentDate() { return appointmentDate; }
    public void setAppointmentDate(Date appointmentDate) { this.appointmentDate = appointmentDate; }

    public int getSlotId() { return slotId; }
    public void setSlotId(int slotId) { this.slotId = slotId; }

    public String getSymptoms() { return symptoms; }
    public void setSymptoms(String symptoms) { this.symptoms = symptoms; }

    public Integer getQueueNumber() { return queueNumber; }
    public void setQueueNumber(Integer queueNumber) { this.queueNumber = queueNumber; }

    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }

    public String getCancelReason() { return cancelReason; }
    public void setCancelReason(String cancelReason) { this.cancelReason = cancelReason; }

    public Timestamp getCreatedAt() { return createdAt; }
    public void setCreatedAt(Timestamp createdAt) { this.createdAt = createdAt; }

    public String getPatientName() { return patientName; }
    public void setPatientName(String patientName) { this.patientName = patientName; }

    public String getPatientPhone() { return patientPhone; }
    public void setPatientPhone(String patientPhone) { this.patientPhone = patientPhone; }

    public String getRelationship() { return relationship; }
    public void setRelationship(String relationship) { this.relationship = relationship; }

    public String getPatientGender() { return patientGender; }
    public void setPatientGender(String patientGender) { this.patientGender = patientGender; }

    public Date getPatientDob() { return patientDob; }
    public void setPatientDob(Date patientDob) { this.patientDob = patientDob; }

    public String getPatientMedicalHistory() { return patientMedicalHistory; }
    public void setPatientMedicalHistory(String patientMedicalHistory) { this.patientMedicalHistory = patientMedicalHistory; }

    public String getRelationshipLabel() {
        if (relationship == null) return "Bản thân";
        return switch (relationship) {
            case "SELF" -> "Bản thân";
            case "PARENT" -> "Bố / Mẹ";
            case "CHILD" -> "Con cái";
            case "SPOUSE" -> "Vợ / Chồng";
            default -> "Người thân";
        };
    }

    public String getPatientGenderLabel() {
        if (patientGender == null) return "Chưa rõ";
        return switch (patientGender) {
            case "MALE" -> "Nam";
            case "FEMALE" -> "Nữ";
            default -> "Khác";
        };
    }

    public String getDoctorName() { return doctorName; }
    public void setDoctorName(String doctorName) { this.doctorName = doctorName; }

    public String getSpecialtyName() { return specialtyName; }
    public void setSpecialtyName(String specialtyName) { this.specialtyName = specialtyName; }

    public String getRoomNumber() { return roomNumber; }
    public void setRoomNumber(String roomNumber) { this.roomNumber = roomNumber; }

    public String getServiceName() { return serviceName; }
    public void setServiceName(String serviceName) { this.serviceName = serviceName; }

    public long getConsultationFee() { return consultationFee; }
    public void setConsultationFee(long consultationFee) { this.consultationFee = consultationFee; }

    public long getServiceFee() { return serviceFee; }
    public void setServiceFee(long serviceFee) { this.serviceFee = serviceFee; }

    public String getSlotLabel() { return slotLabel; }
    public void setSlotLabel(String slotLabel) { this.slotLabel = slotLabel; }

    public boolean isHasReview() { return hasReview; }
    public void setHasReview(boolean hasReview) { this.hasReview = hasReview; }

    public boolean isHasRecord() { return hasRecord; }
    public void setHasRecord(boolean hasRecord) { this.hasRecord = hasRecord; }

    public String getStatusBadgeClass() {
        if (status == null) return "status-badge status-neutral";
        return switch (status) {
            case "PENDING" -> "status-badge status-pending";
            case "CONFIRMED" -> "status-badge status-confirmed";
            case "CHECKED_IN" -> "status-badge status-checkedin";
            case "COMPLETED" -> "status-badge status-completed";
            case "CANCELLED" -> "status-badge status-cancelled";
            default -> "status-badge status-neutral";
        };
    }

    public String getStatusLabel() {
        if (status == null) return "";
        return switch (status) {
            case "PENDING" -> "Chờ xác nhận";
            case "CONFIRMED" -> "Đã đặt hẹn";
            case "CHECKED_IN" -> "Chờ vào khám";
            case "COMPLETED" -> "Đã khám xong";
            case "CANCELLED" -> "Đã hủy";
            default -> status;
        };
    }
}
