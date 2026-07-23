package com.farmmind.backend.service;

import com.farmmind.backend.dto.AiDiagnosisResponse;
import com.farmmind.backend.exception.AiServiceUnavailableException;
import java.io.IOException;
import lombok.RequiredArgsConstructor;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.core.io.ByteArrayResource;
import org.springframework.http.HttpEntity;
import org.springframework.http.HttpHeaders;
import org.springframework.http.HttpMethod;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.stereotype.Service;
import org.springframework.util.LinkedMultiValueMap;
import org.springframework.util.MultiValueMap;
import org.springframework.web.client.RestClientException;
import org.springframework.web.client.RestTemplate;
import org.springframework.web.multipart.MultipartFile;

@Service
@RequiredArgsConstructor
public class AiDiagnosisClient {

    private final RestTemplate restTemplate = new RestTemplate();

    @Value("${ai-service.predict-url:http://localhost:8000/api/predict}")
    private String predictUrl;

    public AiDiagnosisResponse analyze(MultipartFile image) {
        try {
            HttpHeaders headers = new HttpHeaders();
            headers.setContentType(MediaType.MULTIPART_FORM_DATA);

            MultiValueMap<String, Object> body = new LinkedMultiValueMap<>();
            body.add("image", buildImagePart(image));

            HttpEntity<MultiValueMap<String, Object>> request = new HttpEntity<>(body, headers);
            ResponseEntity<AiDiagnosisResponse> response = restTemplate.exchange(
                    predictUrl,
                    HttpMethod.POST,
                    request,
                    AiDiagnosisResponse.class
            );

            AiDiagnosisResponse diagnosis = response.getBody();
            if (diagnosis == null) {
                throw new AiServiceUnavailableException("AI service returned an empty response");
            }

            return diagnosis;
        } catch (IOException exception) {
            throw new AiServiceUnavailableException("Unable to read uploaded image", exception);
        } catch (RestClientException exception) {
            throw new AiServiceUnavailableException("AI service is unavailable", exception);
        }
    }

    private HttpEntity<ByteArrayResource> buildImagePart(MultipartFile image) throws IOException {
        HttpHeaders imageHeaders = new HttpHeaders();
        imageHeaders.setContentType(resolveImageContentType(image));

        ByteArrayResource imageResource = new ByteArrayResource(image.getBytes()) {

            @Override
            public String getFilename() {
                return image.getOriginalFilename();
            }
        };

        return new HttpEntity<>(imageResource, imageHeaders);
    }

    private MediaType resolveImageContentType(MultipartFile image) {
        String contentType = image.getContentType();
        if (contentType == null || contentType.isBlank()) {
            return MediaType.IMAGE_JPEG;
        }

        return MediaType.parseMediaType(contentType);
    }
}
