package com.broadcom.demo;

import org.springframework.web.bind.annotation.*;
import java.util.List;
import java.util.ArrayList;

@RestController
@RequestMapping("/api/books")
public class BookController {

    private final List<Book> books = new ArrayList<>(List.of(
        new Book(1L, "Spring in Action", "Craig Walls"),
        new Book(2L, "Cloud Native Spring in Action", "Thomas Vitale"),
        new Book(3L, "Learning Spring Boot 3.0", "Greg Turnquist")
    ));

    @GetMapping
    public List<Book> getAll() {
        return books;
    }

    @GetMapping("/{id}")
    public Book getById(@PathVariable Long id) {
        return books.stream()
            .filter(b -> b.getId().equals(id))
            .findFirst()
            .orElseThrow(() -> new RuntimeException("Book not found: " + id));
    }

    @PostMapping
    public Book create(@RequestBody Book book) {
        books.add(book);
        return book;
    }
}
