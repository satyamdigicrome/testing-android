# PDFBox's optional JPEG 2000 codec is not bundled. The document compressor
# preserves already encoded image streams and does not decode or encode JPX.
-dontwarn com.gemalto.jp2.JP2Decoder
-dontwarn com.gemalto.jp2.JP2Encoder
