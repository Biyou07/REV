const { createClient } = require('@supabase/supabase-js');
const path = require('path');

// Initialize Supabase client
const supabaseUrl = process.env.SUPABASE_URL;
const supabaseServiceKey = process.env.SUPABASE_SERVICE_KEY;

if (!supabaseUrl || !supabaseServiceKey) {
    console.warn('⚠️ Supabase credentials not found in environment variables');
}

const supabase = supabaseUrl && supabaseServiceKey
    ? createClient(supabaseUrl, supabaseServiceKey)
    : null;

const BUCKET_NAME = 'car-images';

/**
 * Supabase Storage Service
 * Handles image uploads to Supabase storage
 * Images are stored in: car-images/{carId}/{position}.jpg
 */
class SupabaseStorageService {
    /**
     * Upload a single car image to Supabase storage
     * @param {Buffer} fileBuffer - Image file buffer
     * @param {string} carId - Car ID (UUID)
     * @param {number} position - Image position (0-9)
     * @param {string} mimeType - MIME type (e.g., 'image/jpeg')
     * @returns {Promise<string>} Public URL of uploaded image
     */
    async uploadCarImage(fileBuffer, carId, position, mimeType) {
        if (!supabase) {
            throw new Error('Supabase not configured');
        }

        try {
            // Determine file extension from MIME type
            const extension = this.getExtensionFromMimeType(mimeType);

            // Construct file path: car-images/{carId}/{position}.{ext}
            const filePath = `${carId}/${position}${extension}`;

            console.log(`📤 Uploading image to: ${BUCKET_NAME}/${filePath}`);

            // Upload to Supabase storage
            const { data, error } = await supabase.storage
                .from(BUCKET_NAME)
                .upload(filePath, fileBuffer, {
                    contentType: mimeType,
                    upsert: true, // Overwrite if exists
                });

            if (error) {
                console.error('❌ Supabase upload error:', error);
                throw new Error(`Failed to upload image: ${error.message}`);
            }

            console.log('✅ Image uploaded successfully:', data.path);

            // Get public URL
            const { data: urlData } = supabase.storage
                .from(BUCKET_NAME)
                .getPublicUrl(filePath);

            return urlData.publicUrl;
        } catch (error) {
            console.error('❌ Upload error:', error);
            throw error;
        }
    }

    /**
     * Upload multiple car images
     * @param {Array<{buffer: Buffer, mimeType: string}>} files - Array of file objects
     * @param {string} carId - Car ID
     * @returns {Promise<Array<{position: number, url: string}>>} Array of uploaded image data
     */
    async uploadCarImages(files, carId) {
        const uploadPromises = files.map((file, index) =>
            this.uploadCarImage(file.buffer, carId, index, file.mimeType)
                .then(url => ({ position: index, url }))
        );

        return await Promise.all(uploadPromises);
    }

    /**
     * Delete a car image from storage
     * @param {string} carId - Car ID
     * @param {number} position - Image position
     * @returns {Promise<void>}
     */
    async deleteCarImage(carId, position) {
        if (!supabase) {
            throw new Error('Supabase not configured');
        }

        try {
            // Try all common extensions
            const extensions = ['.jpg', '.jpeg', '.png', '.webp'];

            for (const ext of extensions) {
                const filePath = `${carId}/${position}${ext}`;

                const { error } = await supabase.storage
                    .from(BUCKET_NAME)
                    .remove([filePath]);

                if (!error) {
                    console.log(`✅ Deleted image: ${filePath}`);
                    return;
                }
            }
        } catch (error) {
            console.error('❌ Delete error:', error);
            // Don't throw - deletion is best effort
        }
    }

    /**
     * Delete all images for a car
     * @param {string} carId - Car ID
     * @returns {Promise<void>}
     */
    async deleteCarFolder(carId) {
        if (!supabase) {
            throw new Error('Supabase not configured');
        }

        try {
            // List all files in the car's folder
            const { data: files, error: listError } = await supabase.storage
                .from(BUCKET_NAME)
                .list(carId);

            if (listError) {
                console.error('❌ List error:', listError);
                return;
            }

            if (!files || files.length === 0) {
                console.log(`ℹ️ No images found for car ${carId}`);
                return;
            }

            // Delete all files
            const filePaths = files.map(file => `${carId}/${file.name}`);

            const { error: deleteError } = await supabase.storage
                .from(BUCKET_NAME)
                .remove(filePaths);

            if (deleteError) {
                console.error('❌ Delete error:', deleteError);
            } else {
                console.log(`✅ Deleted ${files.length} images for car ${carId}`);
            }
        } catch (error) {
            console.error('❌ Delete folder error:', error);
        }
    }

    /**
     * Get file extension from MIME type
     * @param {string} mimeType - MIME type
     * @returns {string} File extension with dot (e.g., '.jpg')
     */
    getExtensionFromMimeType(mimeType) {
        const mimeMap = {
            'image/jpeg': '.jpg',
            'image/jpg': '.jpg',
            'image/png': '.png',
            'image/webp': '.webp',
            'image/gif': '.gif',
        };

        return mimeMap[mimeType] || '.jpg';
    }
}

module.exports = new SupabaseStorageService();
