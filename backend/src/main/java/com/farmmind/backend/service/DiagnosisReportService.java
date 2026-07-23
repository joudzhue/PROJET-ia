package com.farmmind.backend.service;

public interface DiagnosisReportService {

    byte[] diagnosisReport(Long diagnosisId, String userEmail);

    byte[] fieldReport(Long fieldId, String userEmail);
}
