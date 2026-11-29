import argparse
import sys
import os

def parse_args():
    parser = argparse.ArgumentParser("Rudimentary tool for fixing contacts lists dataset issues.")
    parser.add_argument("-i", "--input", required=True, help="Input file.")
    parser.add_argument("-o", "--output", required=True, help="Output file.")
    parser.add_argument("-t", "--transliteration-table", action="store_true", help="Report transliteration table for selected alphabet")
    return parser.parse_args()

if __name__ == "__main__":
    args = parse_args()
    with open(args.input, 'r', encoding='utf-8') as in_file, open(args.output, 'w', encoding='utf-8') as out_file:
        for line in in_file:
            line = line.replace("a", "а")
            out_file.write(line)
