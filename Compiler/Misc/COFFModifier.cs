using System;
using System.Collections.Generic;
using System.Text;
using System.Buffers.Binary;

namespace GroundCompiler
{
    public class COFFModifier
    {
        // Library prefixes to convert. Add e.g. "msvcrt@" here if you need more.
        List<string> prefixes; // = { "kernel32@", "msvcrt@" };

        const int FileHeaderSize = 20;
        const int SymbolSize = 18;
        const ushort MachineAmd64 = 0x8664;

        public COFFModifier(List<string> prefixes)
        {
            this.prefixes = prefixes.Select(item => item+"@").ToList();
        }

        public void ModifyFile(string filePath)
        {
            string inputPath = filePath;
            string outputPath = filePath;

            try
            {
                byte[] data = File.ReadAllBytes(inputPath);
                int count = RenameSymbols(data);
                if (count > 0 || outputPath != inputPath)
                    File.WriteAllBytes(outputPath, data);
                Console.WriteLine($"{count} symbol(s) renamed, output: {outputPath}");
            }
            catch (Exception e) when (e is IOException or UnauthorizedAccessException or InvalidDataException)
            {
                Console.Error.WriteLine($"Error: {e.Message}");
            }
        }

        static uint ReadUInt32(byte[] data, long offset) => BinaryPrimitives.ReadUInt32LittleEndian(data.AsSpan((int)offset, 4));

        public int RenameSymbols(byte[] data)
        {
            // File header: Machine at 0, PointerToSymbolTable at 8, NumberOfSymbols at 12.
            if (data.Length < FileHeaderSize || BinaryPrimitives.ReadUInt16LittleEndian(data) != MachineAmd64)
                throw new InvalidDataException("not a win64 (x86-64) COFF object file.");

            long symbolTable = ReadUInt32(data, 8);
            long symbolCount = ReadUInt32(data, 12);
            if (symbolTable == 0 || symbolCount == 0)
                return 0;

            // The string table directly follows the symbol table. Its first 4 bytes hold
            // its total size, and name offsets are counted from the start of that field.
            long stringTable = symbolTable + symbolCount * SymbolSize;
            if (stringTable + 4 > data.Length)
                throw new InvalidDataException("the symbol table runs past the end of the file.");
            long stringTableEnd = stringTable + ReadUInt32(data, stringTable);
            if (stringTableEnd > data.Length)
                throw new InvalidDataException("the string table runs past the end of the file.");

            int renamed = 0;
            for (long i = 0; i < symbolCount; i++)
            {
                int entry = (int)(symbolTable + i * SymbolSize);

                // Name field (8 bytes): either the name itself, padded with zeros,
                // or 4 zero bytes followed by an offset into the string table.
                int nameStart = entry;
                int nameLimit = entry + 8;
                if (ReadUInt32(data, entry) == 0)
                {
                    long offset = ReadUInt32(data, entry + 4);
                    if (offset < 4 || stringTable + offset >= stringTableEnd)
                        throw new InvalidDataException($"symbol {i} has an invalid name offset.");
                    nameStart = (int)(stringTable + offset);
                    nameLimit = (int)stringTableEnd;
                }

                int nameLength = data.AsSpan(nameStart, nameLimit - nameStart).IndexOf((byte)0);
                if (nameLength < 0)
                    nameLength = nameLimit - nameStart;

                Span<byte> name = data.AsSpan(nameStart, nameLength);
                string oldName = Encoding.UTF8.GetString(name);

                // '@' and ':' are both one byte, so the name keeps its length and
                // no offset or size elsewhere in the file has to change.
                bool changed = false;
                foreach (string prefix in prefixes)
                {
                    int pos;
                    while ((pos = name.IndexOf(Encoding.UTF8.GetBytes(prefix))) >= 0)
                    {
                        name[pos + prefix.Length - 1] = (byte)':';
                        changed = true;
                    }
                }

                if (changed)
                {
                    //Console.WriteLine($"{oldName} -> {Encoding.UTF8.GetString(name)}");
                    renamed++;
                }

                // Skip the auxiliary records that belong to this symbol; they are not names.
                i += data[entry + 17];
            }
            return renamed;
        }
    }
}
