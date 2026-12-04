#include <cstdint>
#include <cstdio>
#include <cstdlib>

struct S
{
    char data[16];
};

class C
{
    uint32_t x; 
    uint32_t y; 
    uint32_t z; 
    uint32_t w; 

public:
    bool check(const S& s) const;
};

bool C::check(const S& s) const
{
    uint32_t state = 0x128e3fb7;

    for (int i = 0; i < 16 && s.data[i] != '\0'; i++)
    {
        uint32_t value = static_cast<uint32_t>(
            static_cast<int8_t>(s.data[i])
        );

        value ^= state;
        value *= field0;
        value -= field1;

        state = value % field2;
    }

    return state == field3;
}

void check(bool result)
{
    if (result)
    {
        puts("Access granted");
    }
    else
    {
        puts("Access denied");
        exit(-1);
    }
}

void access3(const S& s, const C& c)
{
    if (c.field0 == 0 || c.field2 <= 9)
    {
        check(false);
        return;
    }

    check(c.check(s));
}