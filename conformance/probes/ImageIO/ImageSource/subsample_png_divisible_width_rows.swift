// SPDX-License-Identifier: Apache-2.0
// Linux zlib, 32 x 25 RGB PNG: impulse rows, alternating rows and a mixed pattern. Row records exclude stride padding.
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_subsample_png_divisible_width_rows(_ r: Recorder) {
    let data = Data(base64Encoded: "iVBORw0KGgoAAAANSUhEUgAAACAAAAAZCAIAAADfbbvGAAAD0ElEQVR42mNooDFgGC4W/MdmEVUEGYZXHDD8P4BTHblStPfBBxEbrhPPaEcy0NR0IDnqg1EfUMEHBQEBO/ltmc5pefeKT/Fhucv9Ue3UvfzO0zs8djCyL/U6Nmlya/0dlxxV5si8Q27bG40ZHBQ8//NO2vfrdu1zFZsrub8Pbtu17n/lbA+LjonfS29tS1Iu9c8xsdn6WfPfJjH3QmYG9tKtASbrZ35e+WjTYu3CuSUG0/e+n8i2rts/t3WGTv3D15Vaq4qLM3P3aKSzPk/0WxY9PTX0gYq/5mPPokXOuxNtWRTMfe8bTpunfT9WVUNGvvC25K5ZwsyRvD4S7FOvM96b9pth3iyp55GKBhIaldf1D00z4w61DRFxmXvZ+9mkIP3AyAqBhIPn07n68oJ9S+fw1Dw93azX1VXuOfEAxwzO4/OD2pbNdl37hGWL7uHdZU2H9jue5GC4ELj/+qy6e49tn+r8eVO6+zOD6f76urrJx22XC/zZHbn7/KKqx68tv5v84K7dLn+szJjf1D3iS/TCzfmvipqNDafXfFh9dP1+vrzL4brPF7z5/XI1v1GWcrWm+ZEX3rzL48PSiuertr94Mttw8fqqpMOHFa/zPHjNcObJE9HFrHFJassV3T88yLCc39kUt+q07GmRO29iZ/Mui9J7L+lvcaOgcfrEU2GbhEUvx1z5snSy6LsgM3PB8IYLFSf7Zwr57Yrmvb3kzJ+33bJmXnb1nPEnTjQIti+Mcju0mPUxQzKn55oT5V/bl9q5XW5nZbxwRF+yOTbJqXs1484vB57b1ou22Tmf/1sosWd+YvXZVVa/P//UtNkR3lrees5ss/jXhwlb+FcW234yyrb+OLNlw/Gz+V/F9JTj3wauWFP/MXutldZthl9665zfvuxZo3I1O15Oa1b6y6sbVgj8TPd2UmvrfnrwypI/ssnmaUpF6x+u/bHghWO8cpdc3OW7M2XmXEmN5l8n5fX9ZqvDjAOd4b8viZlJXy1MmbJmbfDzb0JK9hdjOybMuOh/mWFisPAtoWjli4tzJrze6m/8j6/a/ezhCT3cN72DlbhmZ598vKVD+697sRvb7v6jzDdavBWdJ2cx3d58UPlPQ7ar/ea+f7+v73VWqOnOtL686Zf0753JLhWre80/X/tmLb+1OaPkNINGRUWh+dld35SYt5b7lJyZaqx471OZ+sbTBQUKO/VLmd6d8l4rPyWn5K72SbVXcvkri3dknGBUl/V6VjR56fE7KTKqyoV5j45tXyjNkFDgKX900j2p23PzVWKO5EpLbruV93/mYQCiuqiktefXkwAAAABJRU5ErkJggg==")!
    for factor in [2, 4, 8] {
        let label = "factor_\(factor)"
        guard let source = CGImageSourceCreateWithData(data as CFData, nil),
              let image = CGImageSourceCreateImageAtIndex(source, 0, [kCGImageSourceSubsampleFactor: factor] as CFDictionary) else {
            r.record(label, nil)
            continue
        }
        r.record(label + "_layout", [image.width, image.height, image.bitsPerComponent, image.bitsPerPixel, image.bytesPerRow, Int(image.alphaInfo.rawValue), Int(image.bitmapInfo.rawValue)])
        r.record(label + "_model", image.colorSpace?.model.rawValue)
        guard let data = image.dataProvider?.data else { r.record(label + "_rows", nil); continue }
        let bytes = Array(data as Data)
        let rowLength = (image.width * image.bitsPerPixel + 7) / 8
        guard rowLength <= image.bytesPerRow, bytes.count >= image.bytesPerRow * (image.height - 1) + rowLength else {
            r.record(label + "_rows", nil)
            continue
        }
        r.record(label + "_rows", (0..<image.height).map { y in
            let start = y * image.bytesPerRow
            return Array(bytes[start..<(start + rowLength)])
        })
    }
}
