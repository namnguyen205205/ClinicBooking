package model;

import java.sql.Date;
import java.sql.Timestamp;

public class Invoice {
    private int id;
    private int appointmentId;
    private String bookingCode;
    private String patientName;
    private String doctorName;
    private String specialtyName;
    private Date appointmentDate;
    private long consultationFee;
    private long serviceFee;
    private long medicineFee;
    private long totalAmount;
    private String paymentMethod; // CASH, VIETQR, VNPAY
    private String paymentStatus; // UNPAID, PAID
    private Timestamp paidAt;

    public Invoice() {}

    public int getId() { return id; }
    public void setId(int id) { this.id = id; }

    public int getAppointmentId() { return appointmentId; }
    public void setAppointmentId(int appointmentId) { this.appointmentId = appointmentId; }

    public String getBookingCode() { return bookingCode; }
    public void setBookingCode(String bookingCode) { this.bookingCode = bookingCode; }

    public String getPatientName() { return patientName; }
    public void setPatientName(String patientName) { this.patientName = patientName; }

    public String getDoctorName() { return doctorName; }
    public void setDoctorName(String doctorName) { this.doctorName = doctorName; }

    public String getSpecialtyName() { return specialtyName; }
    public void setSpecialtyName(String specialtyName) { this.specialtyName = specialtyName; }

    public Date getAppointmentDate() { return appointmentDate; }
    public void setAppointmentDate(Date appointmentDate) { this.appointmentDate = appointmentDate; }

    public long getConsultationFee() { return consultationFee; }
    public void setConsultationFee(long consultationFee) { this.consultationFee = consultationFee; }

    public long getServiceFee() { return serviceFee; }
    public void setServiceFee(long serviceFee) { this.serviceFee = serviceFee; }

    public long getMedicineFee() { return medicineFee; }
    public void setMedicineFee(long medicineFee) { this.medicineFee = medicineFee; }

    public long getTotalAmount() { return totalAmount; }
    public void setTotalAmount(long totalAmount) { this.totalAmount = totalAmount; }

    public String getPaymentMethod() { return paymentMethod; }
    public void setPaymentMethod(String paymentMethod) { this.paymentMethod = paymentMethod; }

    public String getPaymentStatus() { return paymentStatus; }
    public void setPaymentStatus(String paymentStatus) { this.paymentStatus = paymentStatus; }

    public Timestamp getPaidAt() { return paidAt; }
    public void setPaidAt(Timestamp paidAt) { this.paidAt = paidAt; }
}
