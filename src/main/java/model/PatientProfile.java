package model;

import java.sql.Date;

public class PatientProfile {
    private int id;
    private int userId;
    private String fullName;
    private String relationship; // SELF, PARENT, CHILD, SPOUSE, OTHER
    private String gender;
    private Date dob;
    private String phone;
    private String idCard;
    private String medicalHistory;

    public PatientProfile() {}

    public int getId() { return id; }
    public void setId(int id) { this.id = id; }

    public int getUserId() { return userId; }
    public void setUserId(int userId) { this.userId = userId; }

    public String getFullName() { return fullName; }
    public void setFullName(String fullName) { this.fullName = fullName; }

    public String getRelationship() { return relationship; }
    public void setRelationship(String relationship) { this.relationship = relationship; }

    public String getGender() { return gender; }
    public void setGender(String gender) { this.gender = gender; }

    public Date getDob() { return dob; }
    public void setDob(Date dob) { this.dob = dob; }

    public String getPhone() { return phone; }
    public void setPhone(String phone) { this.phone = phone; }

    public String getIdCard() { return idCard; }
    public void setIdCard(String idCard) { this.idCard = idCard; }

    public String getMedicalHistory() { return medicalHistory; }
    public void setMedicalHistory(String medicalHistory) { this.medicalHistory = medicalHistory; }

    public String getRelationshipLabel() {
        if (relationship == null) return "Khác";
        return switch (relationship) {
            case "SELF" -> "Bản thân";
            case "PARENT" -> "Bố / Mẹ";
            case "CHILD" -> "Con cái";
            case "SPOUSE" -> "Vợ / Chồng";
            default -> "Khác";
        };
    }
}
