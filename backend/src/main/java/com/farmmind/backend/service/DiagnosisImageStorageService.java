package com.farmmind.backend.service;

import com.farmmind.backend.exception.FileStorageException;
import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.StandardCopyOption;
import java.util.Locale;
import java.util.Set;
import java.util.UUID;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;
import org.springframework.util.StringUtils;
import org.springframework.web.multipart.MultipartFile;

@Service
public class DiagnosisImageStorageService {

    private static final Set<String> ALLOWED_EXTENSIONS = Set.of("jpg", "jpeg", "png", "webp");

    private final Path storageDirectory;

    public DiagnosisImageStorageService(
            @Value("${storage.diagnosis-images-dir:uploads/diagnoses}") String storageDirectory
    ) {
        this.storageDirectory = Path.of(storageDirectory).toAbsolutePath().normalize();
    }

    public String store(MultipartFile image) {
        if (image == null || image.isEmpty()) {
            throw new FileStorageException("Uploaded diagnosis image is empty");
        }

        try {
            Files.createDirectories(storageDirectory);

            String extension = resolveExtension(image.getOriginalFilename());
            String filename = UUID.randomUUID() + "." + extension;
            Path destination = storageDirectory.resolve(filename).normalize();

            if (!destination.startsWith(storageDirectory)) {
                throw new FileStorageException("Invalid diagnosis image path");
            }

            Files.copy(image.getInputStream(), destination, StandardCopyOption.REPLACE_EXISTING);
            return "/uploads/diagnoses/" + filename;
        } catch (IOException exception) {
            throw new FileStorageException("Unable to store diagnosis image", exception);
        }
    }

    private String resolveExtension(String originalFilename) {
        String cleanFilename = StringUtils.cleanPath(originalFilename == null ? "" : originalFilename);
        int extensionStart = cleanFilename.lastIndexOf('.');
        String extension = extensionStart >= 0
                ? cleanFilename.substring(extensionStart + 1).toLowerCase(Locale.ROOT)
                : "jpg";

        if (!ALLOWED_EXTENSIONS.contains(extension)) {
            return "jpg";
        }

        return extension;
    }
}
