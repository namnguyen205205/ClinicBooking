package model;

public class TimeSlot {
    private int id;
    private String startTime;
    private String endTime;
    private String shift;

    public TimeSlot() {}

    public int getId() { return id; }
    public void setId(int id) { this.id = id; }

    public String getStartTime() { return startTime; }
    public void setStartTime(String startTime) { this.startTime = startTime; }

    public String getEndTime() { return endTime; }
    public void setEndTime(String endTime) { this.endTime = endTime; }

    public String getShift() { return shift; }
    public void setShift(String shift) { this.shift = shift; }

    public String getLabel() {
        return startTime + " - " + endTime;
    }
}
