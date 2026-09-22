module ValidatedMedia
  extend ActiveSupport::Concern

  private

  def validate_media(attachment, allow_video: false)
    files = attachment.respond_to?(:attachments) ? attachment.attachments : [attachment.attachment].compact
    allowed = %w[image/jpeg image/png image/webp image/gif]
    allowed += %w[video/mp4 video/webm] if allow_video
    files.each do |file|
      errors.add(:base, "Upload a supported image or video") unless allowed.include?(file.blob.content_type)
      errors.add(:base, "Media must be under 20 MB") if file.blob.byte_size > 20.megabytes
    end
  end
end
