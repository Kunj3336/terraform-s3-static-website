# 1. Create S3 Bucket
resource "aws_s3_bucket" "bucketalias" {
  bucket = "web-hosting-titan-folio"

  tags = {
    Name = "My bucket"
  }
}

# 2. Set Ownership Controls
resource "aws_s3_bucket_ownership_controls" "ownershipalias" {
  bucket = aws_s3_bucket.bucketalias.id

  rule {
    object_ownership = "BucketOwnerPreferred"
  }
}

# 3. Disable Public Access Blocks
resource "aws_s3_bucket_public_access_block" "blockaccessalias" {
  bucket = aws_s3_bucket.bucketalias.id

  block_public_acls       = false
  block_public_policy     = false
  ignore_public_acls      = false
  restrict_public_buckets = false
}

# 4. Enable Static Website Hosting
resource "aws_s3_bucket_website_configuration" "configurationalias" {
  bucket = aws_s3_bucket.bucketalias.id

  index_document {
    suffix = "index.html"
  }
}

# 5. Bucket Policy (Allowing Public Reads)
resource "aws_s3_bucket_policy" "public_read_policy" {
  bucket = aws_s3_bucket.bucketalias.id

  depends_on = [aws_s3_bucket_public_access_block.blockaccessalias]

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid       = "PublicReadGetObject"
        Effect    = "Allow"
        Principal = "*"
        Action    = "s3:GetObject"
        Resource  = "${aws_s3_bucket.bucketalias.arn}/*"
      }
    ]
  })
}

# 6. Upload ALL files and folders (HTML, CSS, JS, Images)
resource "aws_s3_object" "upload_portfolio" {
  for_each = fileset("D:/2147_titan_folio/2147_titan_folio/", "**/*")

  bucket = aws_s3_bucket.bucketalias.id
  key    = each.value
  source = "D:/2147_titan_folio/2147_titan_folio/${each.value}"
  acl    = "public-read"

  # Detects file type so the browser renders CSS and Images correctly
  content_type = lookup({
    "html" = "text/html",
    "css"  = "text/css",
    "js"   = "application/javascript",
    "png"  = "image/png",
    "jpg"  = "image/jpeg",
    "jpeg" = "image/jpeg",
    "svg"  = "image/svg+xml"
  }, split(".", each.value)[length(split(".", each.value)) - 1], "text/html")

  depends_on = [
    aws_s3_bucket_ownership_controls.ownershipalias,
    aws_s3_bucket_public_access_block.blockaccessalias
  ]
}

# 7. Output the Website URL
output "website_url" {
  value = "http://${aws_s3_bucket_website_configuration.configurationalias.website_endpoint}"
}