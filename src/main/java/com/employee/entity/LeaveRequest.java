package com.employee.entity;

import javax.persistence.*;
import java.io.Serializable;
import java.sql.Timestamp;
import java.util.Date;

@Entity
@Table(name = "leave_requests")
public class LeaveRequest implements Serializable {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(nullable = false)
    private String username; // Tên tài khoản người gửi đơn

    @Column(name = "leave_note", nullable = false, length = 500)
    private String leaveNote; // Loại nghỉ phép / Ghi chú / Lý do

    @Temporal(TemporalType.DATE)
    @Column(name = "start_date", nullable = false)
    private Date startDate;

    @Temporal(TemporalType.DATE)
    @Column(name = "end_date", nullable = false)
    private Date endDate;

    @Column(nullable = false)
    private String status = "PENDING"; // PENDING, APPROVED, REJECTED

    @Column(name = "created_at")
    private Timestamp createdAt;

    public LeaveRequest() {
        this.createdAt = new Timestamp(System.currentTimeMillis());
    }

    public LeaveRequest(String username, String leaveNote, Date startDate, Date endDate) {
        this.username = username;
        this.leaveNote = leaveNote;
        this.startDate = startDate;
        this.endDate = endDate;
        this.status = "PENDING";
        this.createdAt = new Timestamp(System.currentTimeMillis());
    }

    // Getters and Setters
    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }
    public String getUsername() { return username; }
    public void setUsername(String username) { this.username = username; }
    public String getLeaveNote() { return leaveNote; }
    public void setLeaveNote(String leaveNote) { this.leaveNote = leaveNote; }
    public Date getStartDate() { return startDate; }
    public void setStartDate(Date startDate) { this.startDate = startDate; }
    public Date getEndDate() { return endDate; }
    public void setEndDate(Date endDate) { this.endDate = endDate; }
    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }
    public Timestamp getCreatedAt() { return createdAt; }
    public void setCreatedAt(Timestamp createdAt) { this.createdAt = createdAt; }
}
